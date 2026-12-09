import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novaride_rider/features/rider/account/my_account_all/provider/account_provider.dart';
import 'package:novaride_rider/features/rider/home/ride_safety_sheet.dart';
import 'package:novaride_rider/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

/// Every request fails the way it does with no connectivity.
class _Offline extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      throw const SocketException('offline');
}

void main() {
  testWidgets('a failed SOS tells the rider, and the button is usable again',
      (tester) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (call) async => call.method == 'read' ? 'token' : null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter.baseflow.com/geolocator'),
      (call) async => false, // location off
    );
    HttpOverrides.global = _Offline();
    addTearDown(() => HttpOverrides.global = null);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AccountProvider(),
        child: MaterialApp(
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showRideSafetySheet(context, rideId: 1),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final local = AppLocalizations.of(tester.element(find.text('open')))!;
    await tester.tap(find.byIcon(Icons.sos_rounded));
    await tester.pumpAndSettle();

    expect(find.text(local.sosFailed).hitTestable(), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await tester.pump(const Duration(seconds: 6));
    expect(find.text(local.sosFailed), findsNothing);
  });
}
