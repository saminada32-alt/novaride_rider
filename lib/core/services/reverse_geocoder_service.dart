import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';

/// Readable place name ("جادة ربيع الأول، الحجاز") for a coordinate.
///
/// Asks our own server rather than Google: one tiny request over a connection
/// that is already warm (matters on slow networks), a cache shared by every
/// rider, and no extra use of the maps key on the phone. Never throws: when
/// the lookup can't be done in time the caller simply keeps its placeholder.
class ReverseGeocoderService {
  ReverseGeocoderService._({Future<String?> Function(double, double, String, Duration)? fetcher})
      : _fetcher = fetcher;

  /// For tests: same behaviour, with the network call replaced.
  @visibleForTesting
  ReverseGeocoderService.withFetcher(Future<String?> Function(double, double, String, Duration) fetcher)
      : _fetcher = fetcher;

  static final ReverseGeocoderService instance = ReverseGeocoderService._();

  final Future<String?> Function(double, double, String, Duration)? _fetcher;

  static const _storage = FlutterSecureStorage();
  final Map<String, String> _cache = {};
  final Map<String, Future<String?>> _inFlight = {};

  static String cacheKey(double lat, double lng, String lang) =>
      '${lat.toStringAsFixed(4)},${lng.toStringAsFixed(4)},$lang';

  /// Same spot asked twice (re-opening the sheet) costs nothing; two callers
  /// asking at once share one request.
  Future<String?> addressFor(
    double lat,
    double lng, {
    String lang = 'ar',
    Duration timeout = const Duration(seconds: 6),
  }) {
    final key = cacheKey(lat, lng, lang);
    final cached = _cache[key];
    if (cached != null) return Future.value(cached);
    return _inFlight[key] ??= (_fetcher ?? _fetch)(lat, lng, lang, timeout)
        .then((v) {
          if (v != null) _cache[key] = v;
          return v;
        })
        // Block body on purpose: `() => _inFlight.remove(key)` would hand back
        // the very future being completed, and it would wait for itself forever.
        .whenComplete(() {
          _inFlight.remove(key);
        });
  }

  Future<String?> _fetch(double lat, double lng, String lang, Duration timeout) async {
    final watch = Stopwatch()..start();
    try {
      final token = await _storage.read(key: 'passenger_token');
      if (token == null) return null;

      final res = await http
          .get(
            Uri.parse('${Api.base}/maps/reverse-geocode').replace(
              queryParameters: {
                'lat': lat.toStringAsFixed(6),
                'lng': lng.toStringAsFixed(6),
                'lang': lang == 'en' ? 'en' : 'ar',
              },
            ),
            headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
          )
          .timeout(timeout);
      if (kDebugMode) debugPrint('Reverse geocode: ${res.statusCode} in ${watch.elapsedMilliseconds} ms');
      if (res.statusCode != 200) return null;

      final address = (jsonDecode(utf8.decode(res.bodyBytes)) as Map)['address'];
      return address is String && address.trim().isNotEmpty ? address.trim() : null;
    } catch (e) {
      debugPrint('Reverse geocode failed after ${watch.elapsedMilliseconds} ms: $e');
      return null;
    }
  }
}
