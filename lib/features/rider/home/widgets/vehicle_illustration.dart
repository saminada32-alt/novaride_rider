import 'package:flutter/material.dart';

/// Flat side-view illustration of a ride option (car, taxi, motorcycle, van).
/// Drawn in code so the app needs no image files; to use real artwork instead,
/// swap this widget for an Image.asset in RiderVehicleList.
class VehicleIllustration extends StatelessWidget {
  final String vehicleId;
  final double width;

  const VehicleIllustration({
    super.key,
    required this.vehicleId,
    this.width = 170,
  });

  @override
  Widget build(BuildContext context) {
    // Own artwork wins: drop assets/images/vehicles/<id>.png (car, taxi,
    // motorcycle, van) and it is used; without the file the drawing is shown.
    return SizedBox(
      width: width,
      height: width * 0.5,
      child: Image.asset(
        'assets/images/vehicles/$vehicleId.png',
        fit: BoxFit.contain,
        cacheWidth: (width * 3).round(),
        errorBuilder: (_, _, _) =>
            CustomPaint(painter: _VehiclePainter(vehicleId)),
      ),
    );
  }
}

class _VehiclePainter extends CustomPainter {
  final String id;
  _VehiclePainter(this.id);

  static const _outline = Color(0xFF3A3A3C);
  static const _glass = Color(0xFFBFD3E6);
  static const _tyre = Color(0xFF1C1C1E);
  static const _rim = Color(0xFFD1D1D6);

  @override
  void paint(Canvas canvas, Size size) {
    // Designed on a 120 x 60 canvas, scaled to fit.
    canvas.scale(size.width / 120, size.height / 60);
    switch (id) {
      case 'motorcycle':
        _moto(canvas);
        break;
      case 'van':
        _van(canvas);
        break;
      case 'microbus':
        _van(canvas, windows: 4, stripe: const Color(0xFF2E7D32));
        break;
      case 'suv':
        _sedan(canvas, const Color(0xFF8E9AA6), tall: true);
        break;
      case 'vip':
        _sedan(canvas, const Color(0xFF1C1C1E), vip: true);
        break;
      case 'women':
        _sedan(canvas, const Color(0xFFF48FB1));
        break;
      case 'taxi':
        _sedan(canvas, const Color(0xFFFFC72C), taxiSign: true);
        break;
      default:
        _sedan(canvas, const Color(0xFFF2F2F4));
    }
  }

  void _wheel(Canvas c, double cx, double cy, double r) {
    c.drawCircle(Offset(cx, cy), r, Paint()..color = _tyre);
    c.drawCircle(Offset(cx, cy), r * 0.5, Paint()..color = _rim);
  }

  void _sedan(
    Canvas c,
    Color body, {
    bool taxiSign = false,
    bool tall = false,
    bool vip = false,
  }) {
    final dy = tall ? -3.0 : 0.0; // SUVs sit taller
    final fill = Paint()..color = body;
    final line = Paint()
      ..color = _outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round;

    final shell = Path()
      ..moveTo(8, 40)
      ..lineTo(8, 33)
      ..quadraticBezierTo(8, 29, 14, 28)
      ..lineTo(36, 25)
      ..lineTo(46, 12 + dy)
      ..quadraticBezierTo(48, 10 + dy, 52, 10 + dy)
      ..lineTo(86, 10 + dy)
      ..quadraticBezierTo(91, 10 + dy, 93, 14 + dy)
      ..lineTo(98, 25)
      ..lineTo(108, 28)
      ..quadraticBezierTo(113, 29, 113, 34)
      ..lineTo(113, 40)
      ..close();
    c.drawPath(shell, fill);
    c.drawPath(shell, line);

    final glass = Paint()..color = _glass;
    final w1 = Path()
      ..moveTo(42, 25)
      ..lineTo(49, 14 + dy)
      ..lineTo(65, 14 + dy)
      ..lineTo(65, 25)
      ..close();
    final w2 = Path()
      ..moveTo(69, 25)
      ..lineTo(69, 14 + dy)
      ..lineTo(86, 14 + dy)
      ..quadraticBezierTo(89, 14 + dy, 91, 17 + dy)
      ..lineTo(94, 25)
      ..close();
    c.drawPath(w1, glass);
    c.drawPath(w2, glass);
    c.drawLine(
      Offset(67, 14 + dy),
      const Offset(67, 38),
      line..strokeWidth = 1,
    );
    line.strokeWidth = 1.6;

    if (vip) {
      // Gold waistline.
      c.drawLine(
        const Offset(10, 31),
        const Offset(111, 31),
        Paint()
          ..color = const Color(0xFFD4AF37)
          ..strokeWidth = 1.4,
      );
    }
    if (tall) {
      // Roof rails.
      c.drawLine(
        const Offset(50, 6),
        const Offset(84, 6),
        Paint()
          ..color = _outline
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
    }
    if (taxiSign) {
      c.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(58, 5, 14, 5),
          const Radius.circular(1.5),
        ),
        Paint()..color = _outline,
      );
    }
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(105, 31, 6, 3.5),
        const Radius.circular(1.5),
      ),
      Paint()..color = const Color(0xFFFFE9A8),
    );
    _wheel(c, 32, 42, tall ? 10 : 9);
    _wheel(c, 90, 42, tall ? 10 : 9);
  }

  void _van(Canvas c, {int windows = 2, Color? stripe}) {
    final fill = Paint()..color = const Color(0xFFF2F2F4);
    final line = Paint()
      ..color = _outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round;

    final shell = Path()
      ..moveTo(6, 42)
      ..lineTo(6, 8)
      ..quadraticBezierTo(6, 6, 9, 6)
      ..lineTo(84, 6)
      ..quadraticBezierTo(88, 6, 91, 10)
      ..lineTo(106, 26)
      ..quadraticBezierTo(113, 28, 113, 34)
      ..lineTo(113, 42)
      ..close();
    c.drawPath(shell, fill);
    c.drawPath(shell, line);

    final glass = Paint()..color = _glass;
    // 2 big windows for a van, 4 narrower ones for a microbus.
    final winW = windows == 2 ? 20.0 : 9.0;
    final winGap = windows == 2 ? 4.0 : 2.5;
    for (var i = 0; i < windows; i++) {
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(14 + i * (winW + winGap), 12, winW, 13),
          const Radius.circular(2),
        ),
        glass,
      );
    }
    if (stripe != null) {
      c.drawRect(const Rect.fromLTWH(7, 30, 104, 4), Paint()..color = stripe);
    }
    final windscreen = Path()
      ..moveTo(66, 12)
      ..lineTo(84, 12)
      ..lineTo(98, 26)
      ..lineTo(66, 26)
      ..close();
    c.drawPath(windscreen, glass);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(105, 31, 6, 3.5),
        const Radius.circular(1.5),
      ),
      Paint()..color = const Color(0xFFFFE9A8),
    );
    _wheel(c, 28, 44, 9);
    _wheel(c, 92, 44, 9);
  }

  void _moto(Canvas c) {
    final line = Paint()
      ..color = _outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    _wheel(c, 28, 42, 11);
    _wheel(c, 94, 42, 11);

    final frame = Path()
      ..moveTo(28, 42)
      ..lineTo(48, 26)
      ..lineTo(74, 26)
      ..lineTo(94, 42)
      ..moveTo(48, 26)
      ..lineTo(58, 42)
      ..lineTo(28, 42);
    c.drawPath(frame, line);

    // Tank + seat.
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(56, 17, 22, 9),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFE5392F),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(36, 21, 20, 5),
        const Radius.circular(2.5),
      ),
      Paint()..color = _tyre,
    );
    // Handlebar and front fork.
    c.drawLine(const Offset(82, 26), const Offset(94, 42), line);
    c.drawLine(const Offset(80, 14), const Offset(88, 12), line);
    c.drawLine(const Offset(82, 26), const Offset(80, 14), line);
  }

  @override
  bool shouldRepaint(covariant _VehiclePainter old) => old.id != id;
}
