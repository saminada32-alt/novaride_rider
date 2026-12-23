import 'package:flutter/material.dart';

/// A Syrian licence plate drawn on screen: province code, then the number.
/// Plates that are not 7 digits (motorcycles, taxis, minibuses use free text)
/// are shown as typed, in the same frame.
class SyrianPlateView extends StatelessWidget {
  final String plate;
  final double height;

  const SyrianPlateView({super.key, required this.plate, this.height = 44});

  static String _latinDigits(String s) {
    const ar = '٠١٢٣٤٥٦٧٨٩';
    final b = StringBuffer();
    for (final ch in s.split('')) {
      final i = ar.indexOf(ch);
      b.write(i >= 0 ? '$i' : ch);
    }
    return b.toString();
  }

  /// `(code, number)` for a standard 7-digit plate, otherwise null.
  static (String, String)? split(String raw) {
    final digits = _latinDigits(raw).replaceAll(RegExp(r'\D'), '');
    if (digits.length != 7) return null;
    return (digits.substring(0, 2), digits.substring(2));
  }

  @override
  Widget build(BuildContext context) {
    final text = plate.trim();
    if (text.isEmpty) return const SizedBox.shrink();
    final parts = split(text);
    final big = height * 0.52;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        height: height,
        padding: EdgeInsets.symmetric(horizontal: height * 0.22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(height * 0.2),
          border: Border.all(color: const Color(0xFF111111), width: 2.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (parts != null) ...[
              Text(
                parts.$1,
                style: TextStyle(
                  fontSize: big,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF111111),
                ),
              ),
              Container(
                width: 2,
                height: height * 0.56,
                margin: EdgeInsets.symmetric(horizontal: height * 0.16),
                color: const Color(0xFF111111),
              ),
              Text(
                parts.$2,
                style: TextStyle(
                  fontSize: big,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  color: const Color(0xFF111111),
                ),
              ),
            ] else
              Text(
                text,
                style: TextStyle(
                  fontSize: big * 0.85,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF111111),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
