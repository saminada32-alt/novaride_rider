import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:novaride_rider/features/auth/providers/auth_provider.dart';
import 'package:novaride_rider/features/rider/home/rider_request_sheet.dart';
import 'package:novaride_rider/features/rider/home/widgets/rider_vehicle_chips.dart';
import 'package:novaride_rider/features/rider/promotions/promo_provider.dart';
import 'package:novaride_rider/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('a vehicle picked inside the sheet is the one the sheet uses',
      (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (call) async => null,
    );
    var homeVehicle = 'car';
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
                    onVehicleChanged: (v) => homeVehicle = v,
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

    String selected() => tester
        .widget<RiderVehicleChips>(find.byType(RiderVehicleChips))
        .selectedVehicle;
    expect(selected(), 'car');

    tester
        .widget<RiderVehicleChips>(find.byType(RiderVehicleChips))
        .onChanged('van');
    await tester.pumpAndSettle();

    expect(homeVehicle, 'van');
    expect(selected(), 'van');
  });
}
