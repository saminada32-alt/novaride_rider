import 'package:flutter/material.dart';

/// One look for the whole app: black actions on white, green only as a small
/// accent / success colour. No purple (the Material default) and no navy.
class AppTheme {
  AppTheme._();

  static const ink = Color(0xFF111111);
  static const accentGreen = Color(0xFF16A34A);
  static const _mist = Color(0xFFF1F1F1);

  /// One Arabic-capable family for both languages and both platforms, bundled
  /// with the app (no download, so it also works on a poor connection).
  static const fontFamily = 'Cairo';

  /// Cairo's own line height is ~1.87 em (tall, to fit stacked Arabic marks);
  /// left alone it would make every text box about 50% taller than before.
  static const _lineHeight = 1.35;

  static TextTheme _textTheme() {
    final base = Typography.material2021().black.apply(
          fontFamily: fontFamily,
          bodyColor: ink,
          displayColor: ink,
        );
    TextStyle? tune(TextStyle? s) => s?.copyWith(
          height: _lineHeight,
          leadingDistribution: TextLeadingDistribution.even,
        );
    return TextTheme(
      displayLarge: tune(base.displayLarge),
      displayMedium: tune(base.displayMedium),
      displaySmall: tune(base.displaySmall),
      headlineLarge: tune(base.headlineLarge),
      headlineMedium: tune(base.headlineMedium),
      headlineSmall: tune(base.headlineSmall),
      titleLarge: tune(base.titleLarge),
      titleMedium: tune(base.titleMedium),
      titleSmall: tune(base.titleSmall),
      bodyLarge: tune(base.bodyLarge),
      bodyMedium: tune(base.bodyMedium),
      bodySmall: tune(base.bodySmall),
      labelLarge: tune(base.labelLarge),
      labelMedium: tune(base.labelMedium),
      labelSmall: tune(base.labelSmall),
    );
  }

  static ThemeData light() {
    final scheme = ColorScheme.light(
      primary: ink,
      onPrimary: Colors.white,
      primaryContainer: _mist,
      onPrimaryContainer: ink,
      secondary: accentGreen,
      onSecondary: Colors.white,
      secondaryContainer: _mist,
      onSecondaryContainer: ink,
      tertiary: ink,
      surface: Colors.white,
      onSurface: ink,
      surfaceTint: Colors.transparent,
      error: const Color(0xFFDC2626),
    );

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      textTheme: _textTheme(),
      primaryTextTheme: _textTheme(),
      // Soft fade-and-rise on Android; iOS keeps its native slide + swipe back.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      scaffoldBackgroundColor: Colors.white,
      canvasColor: Colors.white,
      dialogTheme: const DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: const CardThemeData(
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ink,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey.shade300,
          disabledForegroundColor: Colors.grey.shade600,
          elevation: 0,
          shape: buttonShape,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ink,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey.shade300,
          shape: buttonShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: const BorderSide(color: ink),
          shape: buttonShape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: ink),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : Colors.grey.shade500,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? ink : Colors.grey.shade300,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? ink : null,
        ),
        checkColor: WidgetStateProperty.all(Colors.white),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? ink : Colors.grey.shade500,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: ink,
        thumbColor: ink,
        inactiveTrackColor: Colors.grey.shade300,
        overlayColor: ink.withValues(alpha: 0.12),
        valueIndicatorColor: ink,
      ),
      chipTheme: ChipThemeData(
        selectedColor: _mist,
        checkmarkColor: ink,
        side: BorderSide(color: Colors.grey.shade300),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: ink),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: ink,
        selectionColor: ink.withValues(alpha: 0.18),
        selectionHandleColor: ink,
      ),
    );
  }
}
