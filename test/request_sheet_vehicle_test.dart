import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:novaride_rider/features/auth/providers/auth_provider.dart';
import 'package:novaride_rider/features/rider/home/rider_request_sheet.dart';
import 'package:novaride_rider/features/rider/home/widgets/rider_vehicle_list.dart';
import 'package:novaride_rider/features/rider/promotions/promo_provider.dart';
import 'package:novaride_rider/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('no vehicle picker is shown before a destination is chosen',
      (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (call) async => null,
    );
    const homeVehicle = 'car';
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => PromoProvider()),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                // Same presentation as the home screen: a modal route does not
                // rebuild when the screen behind it calls setState.
                onPressed: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => RiderRequestSheet(
                    currentLocation: const LatLng(33.5138, 36.2765),
                    selectedVehicle: homeVehicle,
                    onVehicleChanged: (_) {},
                    onRideCreated: (_) {},
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Cars are offered only once there is a route and a price for each.
    expect(find.byType(RiderVehicleList), findsNothing);
  });

  test('seat counts shown per vehicle type', () {
    expect(RiderVehicleList.seatsFor('van'), 8);
    expect(RiderVehicleList.seatsFor('suv'), 6);
    expect(RiderVehicleList.seatsFor('microbus'), 12);
    expect(RiderVehicleList.seatsFor('motorcycle'), 1);
    expect(RiderVehicleList.seatsFor('car'), 4);
  });
}
