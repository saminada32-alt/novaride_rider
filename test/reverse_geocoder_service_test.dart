import 'package:flutter_test/flutter_test.dart';
import 'package:novaride_rider/core/services/reverse_geocoder_service.dart';

void main() {
  test('completes with the address (it used to wait on itself forever)', () async {
    final s = ReverseGeocoderService.withFetcher((_, _, _, _) async => 'جادة ربيع الأول، الحجاز');

    final address = await s
        .addressFor(33.5102, 36.2913)
        .timeout(const Duration(seconds: 2));

    expect(address, 'جادة ربيع الأول، الحجاز');
  });

  test('asks the server once for the same spot, even for simultaneous callers', () async {
    var calls = 0;
    final s = ReverseGeocoderService.withFetcher((_, _, _, _) async {
      calls++;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return 'الحجاز';
    });

    final both = await Future.wait([s.addressFor(33.5102, 36.2913), s.addressFor(33.51021, 36.29131)]);
    final later = await s.addressFor(33.5102, 36.2913);

    expect(both, ['الحجاز', 'الحجاز']);
    expect(later, 'الحجاز');
    expect(calls, 1); // simultaneous callers shared one request, the third hit the cache
  });

  test('a failed lookup is not remembered, so the next try can succeed', () async {
    var calls = 0;
    final s = ReverseGeocoderService.withFetcher((_, _, _, _) async => ++calls == 1 ? null : 'حلب');

    expect(await s.addressFor(36.2, 37.1).timeout(const Duration(seconds: 2)), isNull);
    expect(await s.addressFor(36.2, 37.1).timeout(const Duration(seconds: 2)), 'حلب');
  });

  test('different languages are cached separately', () async {
    final s = ReverseGeocoderService.withFetcher((_, _, lang, _) async => lang == 'en' ? 'Hijaz' : 'الحجاز');

    expect(await s.addressFor(33.5, 36.2, lang: 'ar'), 'الحجاز');
    expect(await s.addressFor(33.5, 36.2, lang: 'en'), 'Hijaz');
  });
}
