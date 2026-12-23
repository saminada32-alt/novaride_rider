import 'package:flutter_test/flutter_test.dart';
import 'package:novaride_rider/features/rider/home/widgets/quick_places_row.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('coordinates are reused only while the address is unchanged', () async {
    await QuickPlaceStore.save(
      QuickPlaceKind.home,
      const QuickPlace('المزة', lat: 33.5, lng: 36.2),
    );

    final same = await QuickPlaceStore.resolve(QuickPlaceKind.home, 'المزة');
    expect(same.lat, 33.5);
    expect(same.lng, 36.2);

    final changed =
        await QuickPlaceStore.resolve(QuickPlaceKind.home, 'المالكي');
    expect(changed.lat, isNull);
    expect(changed.address, 'المالكي');
  });

  test('home and work are kept apart', () async {
    await QuickPlaceStore.save(
      QuickPlaceKind.work,
      const QuickPlace('كفرسوسة', lat: 1, lng: 2),
    );
    final home = await QuickPlaceStore.resolve(QuickPlaceKind.home, 'كفرسوسة');
    expect(home.lat, isNull);
  });
}
