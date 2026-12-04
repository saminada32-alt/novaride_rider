import 'package:http/http.dart' as http;
import 'core/network/shared_http_client.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:provider/provider.dart';

import 'core/services/app_controller.dart';
import 'core/services/crash_reporting.dart';
import 'core/services/network_connectivity_service.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/rider/account/my_account_all/provider/account_provider.dart';
import 'features/rider/promotions/promo_provider.dart';
import 'app.dart';

@pragma('vm:entry-point')
Future<void> _fcmBackground(RemoteMessage msg) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
}

/// Everything runs inside one zone that hands out the shared, keep-alive
/// HTTP client (see shared_http_client.dart).
void main() => http.runWithClient(_main, () => _sharedClient);

final _sharedClient = buildSharedHttpClient();

Future<void> _main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FirebaseMessaging.onBackgroundMessage(_fcmBackground);

  final appController = AppController();
  try {
    await Future.wait([
      Firebase.initializeApp(),
      appController.loadLocale(),
    ]);
  } catch (e) {
    debugPrint('Firebase init failed: $e');
    await appController.loadLocale();
  }
  // Must run before runApp() — otherwise a crash during the very first
  // frame (splash screen, early widget init) goes unreported entirely.
  await CrashReporting.init();

  final promoProvider = PromoProvider();
  final networkService = NetworkConnectivityService();
  unawaited(promoProvider.load());
  unawaited(networkService.start());

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: appController),
        ChangeNotifierProvider.value(value: networkService),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AccountProvider()),
        ChangeNotifierProvider.value(value: promoProvider),
      ],
      child: const MyApp(),
    ),
  );
}
