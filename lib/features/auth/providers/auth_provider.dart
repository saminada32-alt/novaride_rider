import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../models/passenger_model.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/services/rider_fcm_service.dart';
import '../../../core/utils/auth_error_messages.dart';
import '../../../core/utils/jwt_utils.dart';
import '../../../core/utils/resilient_http.dart';
import '../../../core/utils/session_cache.dart';
import '../../rider/account/my_account_all/service/account_service.dart';

enum RiderStatus { notLoggedIn, newUser, returning }

/// What happened when the app tried to renew its session.
enum RefreshOutcome { refreshed, transientFailure, sessionInvalid, noSession }

class AuthProvider extends ChangeNotifier with WidgetsBindingObserver {
  AuthProvider() {
    WidgetsBinding.instance.addObserver(this);
    // Backstop for long foreground sessions; resume and startup cover the rest.
    _renewTimer = Timer.periodic(
      const Duration(minutes: 30),
      (_) => unawaited(ensureFreshToken()),
    );
  }

  Timer? _renewTimer;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _token != null) {
      unawaited(ensureFreshToken());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _renewTimer?.cancel();
    super.dispose();
  }

  static const _storage = FlutterSecureStorage();
  static const _refreshKey = 'passenger_refresh_token';
  Future<RefreshOutcome>? _refreshing;

  Future<String?> _readRefreshToken() async {
    try {
      return await _storage.read(key: _refreshKey);
    } catch (_) {
      try {
        await _storage.delete(key: _refreshKey);
      } catch (_) {}
      return null;
    }
  }

  /// Trades the stored refresh token for a new access token (and the next
  /// refresh token — each one works once). Calls made while one is already
  /// running share its result, so a resume and a timer can't use the same
  /// token twice.
  Future<RefreshOutcome> _refreshSession() {
    return _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);
  }

  Future<RefreshOutcome> _doRefresh() async {
    final refresh = await _readRefreshToken();
    if (refresh == null) return RefreshOutcome.noSession;

    try {
      final res = await http
          .post(
            Uri.parse('${Api.base}/auth/refresh'),
            headers: _h,
            body: jsonEncode({'refresh_token': refresh}),
          )
          .timeout(const Duration(seconds: 20));

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final data = ResilientHttp.decodeJson(res);
        final access = data['access_token']?.toString();
        final next = data['refresh_token']?.toString();
        if (access == null || next == null)
          return RefreshOutcome.transientFailure;
        await _storage.write(key: 'passenger_token', value: access);
        await _storage.write(key: _refreshKey, value: next);
        return RefreshOutcome.refreshed;
      }

      if (res.statusCode == 401) {
        final data = ResilientHttp.decodeJson(res);
        final msg = data['message'];
        final code = data['code'] ?? (msg is Map ? msg['code'] : null);
        if (code == 'REFRESH_RACE') {
          // Another call rotated it a moment ago; its result is already stored.
          final now = await _readRefreshToken();
          return now != null && now != refresh
              ? RefreshOutcome.refreshed
              : RefreshOutcome.transientFailure;
        }
        return RefreshOutcome.sessionInvalid;
      }
      return RefreshOutcome.transientFailure;
    } catch (e) {
      debugPrint('Session refresh failed: $e');
      return RefreshOutcome.transientFailure;
    }
  }

  /// Renew the session while the access token still has a comfortable margin,
  /// so requests never go out with an expired one. Returns whether the app
  /// still has a usable session afterwards. A failed attempt (no network)
  /// keeps the user signed in; only a refused refresh token signs them out.
  Future<bool> ensureFreshToken({bool force = false}) async {
    final current = _token ?? await _readTokenSafely();
    if (current == null) return false;

    final expiry = JwtUtils.expiry(current);
    final remaining = expiry?.difference(DateTime.now());
    final stillValid = remaining != null && remaining > Duration.zero;
    if (!force && remaining != null && remaining > const Duration(hours: 12)) {
      return true;
    }

    switch (await _refreshSession()) {
      case RefreshOutcome.refreshed:
        _token = await _readTokenSafely();
        notifyListeners();
        return true;
      case RefreshOutcome.sessionInvalid:
        await logout();
        return false;
      case RefreshOutcome.noSession:
        // An expired access token with no refresh token (e.g. left over from
        // an older build) can never recover: sign out so the login screen
        // shows instead of a home screen whose every request is a 401.
        if (!stillValid) {
          await logout();
          return false;
        }
        return true;
      case RefreshOutcome.transientFailure:
        return stillValid;
    }
  }

  static const _h = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  PassengerModel? _passenger;
  String? _token;
  String? _localProfilePreview;
  bool _isNew = false;
  String? _error;
  bool _loading = false;
  bool _sendingOtp = false;
  bool _verifying = false;

  bool get sendingOtp => _sendingOtp;
  bool get verifying => _verifying;
  bool get loading => _verifying || _loading;

  PassengerModel? get passenger => _passenger;
  String? get token => _token;
  String? get localProfilePreview => _localProfilePreview;
  bool get isNew => _isNew;
  String? get error => _error;
  bool get isAccountNotFound => _error == authErrAccountNotFound;

  // ─── فحص الحالة عند فتح التطبيق ──────────────────────────
  // Fast path first: on Syria's networks a single sessionGet attempt can
  // take up to 25s, times 3 retries — the splash screen must never make a
  // returning user stare at a spinner for a minute when we already know
  // their status from last time. If a cached answer exists, decide the
  // navigation immediately and verify with the server silently afterward;
  // only block on the network when there's truly nothing cached yet.
  /// Secure storage's encrypted entry can become undecipherable (e.g. the
  /// app was previously installed with a different signing key, or the
  /// Android Keystore entry was invalidated by the OS) and throws a
  /// PlatformException instead of returning null. Treat that exactly like
  /// "no token" and wipe the now-unreadable entry so later reads of the
  /// same key stop throwing too — this is what was crashing the app
  /// instantly on launch instead of just routing to the welcome screen.
  Future<String?> _readTokenSafely() async {
    try {
      return await _storage.read(key: 'passenger_token');
    } catch (e) {
      debugPrint('Secure storage read failed, clearing token: $e');
      try {
        await _storage.delete(key: 'passenger_token');
      } catch (_) {}
      return null;
    }
  }

  Future<RiderStatus> checkStatus({bool retried = false}) async {
    var tok = await _readTokenSafely();
    if (tok == null) return RiderStatus.notLoggedIn;
    _token = tok;

    // An already-expired token can't be used for anything, so renew it before
    // going on; one that merely needs renewing is renewed in the background
    // so the splash screen never waits on a slow network for it.
    final expiry = JwtUtils.expiry(tok);
    if (expiry != null && expiry.isBefore(DateTime.now())) {
      await ensureFreshToken(force: true);
      tok = await _readTokenSafely();
      if (tok == null) return RiderStatus.notLoggedIn;
      _token = tok;
    } else {
      unawaited(ensureFreshToken());
    }

    final cachedCompleted = await SessionCache.loadRiderProfileCompleted();
    if (cachedCompleted != null) {
      unawaited(_refreshRiderInBackground(tok));
      return cachedCompleted ? RiderStatus.returning : RiderStatus.newUser;
    }

    try {
      final res = await ResilientHttp.sessionGet(
        Uri.parse('${Api.base}${Api.passengerMe}'),
        headers: {..._h, 'Authorization': 'Bearer $tok'},
      );

      if (res.statusCode == 401) {
        // Refused: renew once and ask again before giving up on the session.
        if (!retried && await ensureFreshToken(force: true) && _token != null) {
          return checkStatus(retried: true);
        }
        if (_token == null)
          return RiderStatus.notLoggedIn; // revoked → already signed out
        if (retried) {
          await logout(); // still refused with a fresh token: the account is gone
          return RiderStatus.notLoggedIn;
        }
        return await _statusFromCache(
          fallback: RiderStatus.returning,
        ); // couldn't reach the server
      }

      if (res.statusCode == 200) {
        _passenger = PassengerModel.fromJson(
          jsonDecode(utf8.decode(res.bodyBytes)),
        );
        notifyListeners();
        unawaited(RiderFcmService.instance.uploadTokenIfLoggedIn());
        await SessionCache.saveRiderProfileCompleted(
          _passenger!.profileCompleted,
        );
        return _passenger!.profileCompleted
            ? RiderStatus.returning
            : RiderStatus.newUser;
      }

      final status = await _statusFromCache(fallback: RiderStatus.returning);
      unawaited(_refreshRiderInBackground(tok));
      return status;
    } catch (_) {
      final status = await _statusFromCache(fallback: RiderStatus.returning);
      unawaited(_refreshRiderInBackground(tok));
      return status;
    }
  }

  Future<void> _refreshRiderInBackground(
    String tok, {
    bool retried = false,
  }) async {
    try {
      final res = await ResilientHttp.get(
        Uri.parse('${Api.base}${Api.passengerMe}'),
        headers: {..._h, 'Authorization': 'Bearer $tok'},
      );
      if (res.statusCode == 401) {
        // The access token was refused. Renew it and ask again;
        // ensureFreshToken signs the user out itself if the session was
        // revoked, and leaves the cached state alone when it just couldn't
        // reach the server. Refused even with a fresh token → the account is gone.
        if (!await ensureFreshToken(force: true) || _token == null) return;
        if (retried) {
          await logout();
          return;
        }
        return _refreshRiderInBackground(_token!, retried: true);
      }
      if (res.statusCode != 200) return;
      _passenger = PassengerModel.fromJson(
        jsonDecode(utf8.decode(res.bodyBytes)),
      );
      await SessionCache.saveRiderProfileCompleted(
        _passenger!.profileCompleted,
      );
      notifyListeners();
    } catch (_) {}
  }

  Future<RiderStatus> _statusFromCache({required RiderStatus fallback}) async {
    final completed = await SessionCache.loadRiderProfileCompleted();
    if (completed == true) return RiderStatus.returning;
    if (completed == false) return RiderStatus.newUser;
    return fallback;
  }

  // ─── Send OTP ─────────────────────────────────────────────
  Future<bool> sendLoginOtp(String phone) => sendOtp(phone, forLogin: true);

  Future<bool> sendOtp(String phone, {bool forLogin = false}) async {
    if (_sendingOtp) return false;
    _sendingOtp = true;
    _error = null;
    notifyListeners();
    try {
      final body = <String, dynamic>{'phone': phone, 'role': 'PASSENGER'};
      if (forLogin) body['intent'] = 'login';

      final res = await ResilientHttp.authSendPost(
        Uri.parse('${Api.base}${Api.sendOtp}'),
        headers: _h,
        body: jsonEncode(body),
      );

      final data = ResilientHttp.decodeJson(res);

      if (res.statusCode == 200 || res.statusCode == 201) {
        _sendingOtp = false;
        notifyListeners();
        return true;
      }
      if (res.statusCode == 404) {
        _error = authErrAccountNotFound;
      } else if (data['code'] == 'SMS_DELIVERY_FAILED') {
        _error = authErrSendOtp;
      } else if (data['code'] == 'LEGAL_CONSENT_REQUIRED') {
        _error = data['message']?.toString() ?? 'Legal consent required';
      } else {
        _error = data['message']?.toString() ?? authErrSendOtp;
      }
      _sendingOtp = false;
      notifyListeners();
      return false;
    } on TimeoutException {
      _error = authErrServerTimeout;
      _sendingOtp = false;
      notifyListeners();
      return false;
    } on SocketException {
      _error = authErrNoConnection;
      _sendingOtp = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
      if (_error!.isEmpty) _error = authErrSendOtp;
      _sendingOtp = false;
      notifyListeners();
      return false;
    }
  }

  // ─── Verify OTP ───────────────────────────────────────────
  Future<bool> verifyOtp(
    String phone,
    String otp, {
    List<Map<String, String>>? consents,
  }) async {
    _verifying = true;
    _error = null;
    notifyListeners();
    try {
      final body = <String, dynamic>{
        'phone': phone,
        'otp': otp,
        'role': 'PASSENGER',
      };
      if (consents != null && consents.isNotEmpty) {
        body['consents'] = consents;
      }

      final res = await ResilientHttp.authPost(
        Uri.parse('${Api.base}${Api.verifyOtp}'),
        headers: _h,
        body: jsonEncode(body),
      );

      final data = ResilientHttp.decodeJson(res);

      if (res.statusCode == 200 || res.statusCode == 201) {
        final tok = data['access_token']?.toString();
        if (tok == null) {
          _error = authErrInvalidResponse;
          _verifying = false;
          notifyListeners();
          return false;
        }

        _token = tok;
        _isNew = data['isNew'] ?? false;
        await _storage.write(key: 'passenger_token', value: tok);
        final refresh = data['refresh_token']?.toString();
        if (refresh != null)
          await _storage.write(key: _refreshKey, value: refresh);

        if (data['user'] != null) {
          _passenger = PassengerModel.fromJson(data['user']);
          await SessionCache.saveRiderProfileCompleted(
            _passenger!.profileCompleted,
          );
        }

        _verifying = false;
        notifyListeners();
        unawaited(RiderFcmService.instance.uploadTokenIfLoggedIn());
        return true;
      }

      final msg = data['message'];
      if (data['code'] == 'LEGAL_CONSENT_REQUIRED') {
        _error = msg?.toString() ?? 'Legal consent required';
      } else {
        _error = msg is List
            ? msg.join(', ')
            : msg?.toString() ?? authErrInvalidOtp;
      }
      _verifying = false;
      notifyListeners();
      return false;
    } on TimeoutException {
      _error = authErrServerTimeout;
      _verifying = false;
      notifyListeners();
      return false;
    } on SocketException {
      _error = authErrNoConnection;
      _verifying = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
      if (_error!.isEmpty) _error = authErrInvalidOtp;
      _verifying = false;
      notifyListeners();
      return false;
    }
  }

  // ─── Update Profile ───────────────────────────────────────
  Future<bool> updateProfile(Map<String, dynamic> body) async {
    if (_token == null) return false;
    _begin();
    try {
      final res = await http
          .patch(
            Uri.parse('${Api.base}${Api.passengerMe}'),
            headers: {..._h, 'Authorization': 'Bearer $_token'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      if (res.statusCode == 200) {
        _passenger = PassengerModel.fromJson(
          jsonDecode(utf8.decode(res.bodyBytes)),
        );
        await SessionCache.saveRiderProfileCompleted(
          _passenger!.profileCompleted,
        );
        _loading = false;
        notifyListeners();
        return true;
      }
      _fail(authErrUpdateProfile);
      return false;
    } catch (e) {
      _fail(authErrNetwork);
      return false;
    }
  }

  void clearLocalProfilePreview() {
    if (_localProfilePreview == null) return;
    _localProfilePreview = null;
    notifyListeners();
  }

  Future<bool> uploadProfilePhoto(File file) async {
    if (_token == null) return false;
    _error = null;
    _localProfilePreview = file.path;
    _passenger = _passenger?.copyWith(profileImage: file.path);
    notifyListeners();
    try {
      final path = await AccountService.instance.uploadProfilePhoto(file);
      if (path == null) {
        _error = authErrUploadPhoto;
        notifyListeners();
        return false;
      }
      _passenger = _passenger?.copyWith(profileImage: path);
      notifyListeners();
      return true;
    } catch (e) {
      _error = authErrNetwork;
      notifyListeners();
      return false;
    }
  }

  Future<void> refreshProfile() async {
    if (_token == null) return;
    try {
      final data = await AccountService.instance.getProfile();
      if (data != null) {
        _passenger = PassengerModel.fromJson(data);
        notifyListeners();
      }
    } catch (_) {}
  }

  // ─── Logout ───────────────────────────────────────────────
  Future<void> logout() async {
    final refresh = await _readRefreshToken();
    if (refresh != null) {
      // Best effort: ending the session server-side must never block signing out.
      try {
        await http
            .post(
              Uri.parse('${Api.base}/auth/logout'),
              headers: _h,
              body: jsonEncode({'refresh_token': refresh}),
            )
            .timeout(const Duration(seconds: 6));
      } catch (_) {}
    }
    await _storage.delete(key: 'passenger_token');
    await _storage.delete(key: _refreshKey);
    await SessionCache.clearRider();
    _passenger = null;
    _token = null;
    notifyListeners();
  }

  void _begin() {
    _loading = true;
    _error = null;
    notifyListeners();
  }

  void _fail(String e) {
    _error = e.replaceAll('Exception: ', '');
    _loading = false;
    notifyListeners();
  }
}
