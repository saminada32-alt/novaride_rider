import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';

class PlacePrediction {
  final String placeId;
  final String main;
  final String secondary;
  final String description;

  const PlacePrediction({
    required this.placeId,
    required this.main,
    required this.secondary,
    required this.description,
  });

  factory PlacePrediction.fromJson(Map<String, dynamic> j) => PlacePrediction(
        placeId: j['placeId'].toString(),
        main: j['main']?.toString() ?? '',
        secondary: j['secondary']?.toString() ?? '',
        description: j['description']?.toString() ?? '',
      );
}

class PlaceLocation {
  final String address;
  final double lat;
  final double lng;

  const PlaceLocation({required this.address, required this.lat, required this.lng});

  factory PlaceLocation.fromJson(Map<String, dynamic> j) => PlaceLocation(
        address: j['address']?.toString() ?? '',
        lat: (j['lat'] as num).toDouble(),
        lng: (j['lng'] as num).toDouble(),
      );
}

/// Place search through our own server (see `/maps/places/*`).
///
/// Google is no longer called from the phone: on a slow mobile network that
/// meant a fresh DNS + TLS handshake and a large JSON body per keystroke. Here
/// it is one small request on the app's already-open connection, answered from
/// a cache shared by all riders. Every call returns null (never throws) when it
/// could not be answered, so screens just keep what they were showing.
class PlacesApiService {
  PlacesApiService._({Future<Map<String, dynamic>?> Function(String, Map<String, String>, Duration)? getJson})
      : _getJson = getJson;

  /// For tests: same behaviour with the network call replaced.
  @visibleForTesting
  PlacesApiService.withGetter(Future<Map<String, dynamic>?> Function(String, Map<String, String>, Duration) getJson)
      : _getJson = getJson;

  static final PlacesApiService instance = PlacesApiService._();

  static const _storage = FlutterSecureStorage();
  // Slow networks need room: the server itself gives Google up to 4 s.
  static const _timeout = Duration(seconds: 10);

  final Future<Map<String, dynamic>?> Function(String, Map<String, String>, Duration)? _getJson;
  final Map<String, List<PlacePrediction>> _suggestionCache = {};
  final Map<String, PlaceLocation> _locationCache = {};

  /// Suggestions for [text]; `null` when the server couldn't answer. A query
  /// typed before is answered instantly from the phone's own memory.
  Future<List<PlacePrediction>?> autocomplete(
    String text, {
    double? lat,
    double? lng,
    int radiusMeters = 50000,
    String lang = 'ar',
  }) async {
    final q = text.trim();
    if (q.length < 2) return const [];
    final bias = lat != null && lng != null;
    final key = '$lang|${bias ? '${lat.toStringAsFixed(1)},${lng.toStringAsFixed(1)}' : '-'}|${q.toLowerCase()}';
    final cached = _suggestionCache[key];
    if (cached != null) return cached;

    final json = await (_getJson ?? _fetch)('/maps/places/autocomplete', {
      'q': q,
      'lang': lang == 'en' ? 'en' : 'ar',
      if (bias) 'lat': lat.toStringAsFixed(5),
      if (bias) 'lng': lng.toStringAsFixed(5),
      if (bias) 'radius': '$radiusMeters',
    }, _timeout);
    final list = json?['predictions'];
    if (list is! List) return null;
    final result = list.whereType<Map<String, dynamic>>().map(PlacePrediction.fromJson).toList();
    _suggestionCache[key] = result;
    return result;
  }

  /// Coordinates and address of a suggestion the rider tapped.
  Future<PlaceLocation?> details(String placeId, {String lang = 'ar'}) =>
      _location('d|$lang|$placeId', '/maps/places/details', {'placeId': placeId, 'lang': lang == 'en' ? 'en' : 'ar'});

  /// Coordinates for an address that was saved as plain text.
  Future<PlaceLocation?> geocode(String address, {String lang = 'ar'}) {
    final a = address.trim();
    if (a.length < 2) return Future.value(null);
    return _location('g|$lang|${a.toLowerCase()}', '/maps/geocode', {'address': a, 'lang': lang == 'en' ? 'en' : 'ar'});
  }

  Future<PlaceLocation?> _location(String key, String path, Map<String, String> query) async {
    final cached = _locationCache[key];
    if (cached != null) return cached;
    final json = await (_getJson ?? _fetch)(path, query, _timeout);
    if (json == null || json['lat'] is! num || json['lng'] is! num) return null;
    return _locationCache[key] = PlaceLocation.fromJson(json);
  }

  Future<Map<String, dynamic>?> _fetch(String path, Map<String, String> query, Duration timeout) async {
    final watch = Stopwatch()..start();
    try {
      final token = await _storage.read(key: 'passenger_token');
      if (token == null) return null;
      final res = await http
          .get(
            Uri.parse('${Api.base}$path').replace(queryParameters: query),
            headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
          )
          .timeout(timeout);
      if (kDebugMode) debugPrint('$path: ${res.statusCode} in ${watch.elapsedMilliseconds} ms');
      if (res.statusCode != 200) return null;
      final body = jsonDecode(utf8.decode(res.bodyBytes));
      return body is Map<String, dynamic> ? body : null;
    } catch (e) {
      debugPrint('$path failed after ${watch.elapsedMilliseconds} ms: $e');
      return null;
    }
  }
}
