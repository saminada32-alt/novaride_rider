import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:novaride_rider/core/widgets/empty_state.dart';
import 'package:novaride_rider/core/widgets/skeleton.dart';
import 'package:novaride_rider/l10n/app_localizations.dart';

Widget _wrap(Widget child, {bool reduceMotion = false}) => MaterialApp(
  locale: const Locale('ar'),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, c) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
    child: c!,
  ),
  home: Scaffold(body: child),
);

void main() {
  testWidgets('SkeletonList fills the screen with rows and no spinner', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const SkeletonList()));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(SkeletonRow), findsWidgets);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('skeleton shows still shapes when animations are disabled', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const SkeletonPage(), reduceMotion: true));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(ShaderMask), findsNothing);
    expect(find.byType(SkeletonBox), findsWidgets);
  });

  testWidgets('SkeletonList survives a tiny screen', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_wrap(const SkeletonList(rowHeight: 110)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  });

  testWidgets('EmptyState shows title/subtitle and runs its action', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(
        EmptyState(
          icon: Icons.event_busy_rounded,
          title: 'لا يوجد شيء',
          subtitle: 'تلميح',
          actionLabel: 'جرّب',
          onAction: () => taps++,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('لا يوجد شيء'), findsOneWidget);
    expect(find.text('تلميح'), findsOneWidget);
    await tester.tap(find.text('جرّب'));
    expect(taps, 1);
  });

  testWidgets('EmptyState fits a tiny screen with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _wrap(
        EmptyState(
          icon: Icons.route_rounded,
          title: 'لا توجد رحلات بعد' * 3,
          subtitle: 'ستظهر هنا رحلاتك عند اكتمالها' * 3,
          actionLabel: 'حجز الآن',
          onAction: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
