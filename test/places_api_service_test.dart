import 'package:flutter_test/flutter_test.dart';
import 'package:novaride_rider/core/services/places_api_service.dart';

void main() {
  group('PlacesApiService', () {
    test('asks the server once per query and answers a repeat from memory', () async {
      var calls = 0;
      Map<String, String>? seen;
      final svc = PlacesApiService.withGetter((path, query, timeout) async {
        calls++;
        seen = query;
        expect(path, '/maps/places/autocomplete');
        return {
          'predictions': [
            {'placeId': 'ChIJaaaaaaaaaa', 'main': 'المزة', 'secondary': 'دمشق', 'description': 'المزة، دمشق'},
          ],
        };
      });

      final first = await svc.autocomplete(' مزة ', lat: 33.51, lng: 36.29, lang: 'ar');
      final again = await svc.autocomplete('مزة', lat: 33.52, lng: 36.28, lang: 'ar');

      expect(first!.single.main, 'المزة');
      expect(again!.single.placeId, 'ChIJaaaaaaaaaa');
      expect(calls, 1);
      expect(seen!['q'], 'مزة');
      expect(seen!['lat'], '33.51000');
      expect(seen!['lang'], 'ar');
    });

    test('a one-letter query never leaves the phone', () async {
      var calls = 0;
      final svc = PlacesApiService.withGetter((_, __, ___) async {
        calls++;
        return {'predictions': []};
      });
      expect(await svc.autocomplete('م'), isEmpty);
      expect(calls, 0);
    });

    test('returns null on a failure and does not remember it', () async {
      var calls = 0;
      final svc = PlacesApiService.withGetter((_, __, ___) async {
        calls++;
        return calls == 1 ? null : {'predictions': []};
      });
      expect(await svc.autocomplete('mazzeh', lang: 'en'), isNull);
      expect(await svc.autocomplete('mazzeh', lang: 'en'), isEmpty);
      expect(calls, 2);
    });

    test('details gives coordinates and is cached', () async {
      var calls = 0;
      final svc = PlacesApiService.withGetter((path, query, _) async {
        calls++;
        expect(path, '/maps/places/details');
        expect(query['placeId'], 'ChIJaaaaaaaaaa');
        return {'address': 'المزة، دمشق', 'lat': 33.5, 'lng': 36.25};
      });
      final a = await svc.details('ChIJaaaaaaaaaa');
      await svc.details('ChIJaaaaaaaaaa');
      expect(a!.lat, 33.5);
      expect(a.address, 'المزة، دمشق');
      expect(calls, 1);
    });

    test('geocode returns null when the server has nothing', () async {
      final svc = PlacesApiService.withGetter((_, __, ___) async => null);
      expect(await svc.geocode('مكان'), isNull);
      expect(await svc.geocode('م'), isNull);
    });
  });
}
