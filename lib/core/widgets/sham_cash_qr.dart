import 'package:flutter/material.dart';

/// The company's Sham Cash QR: scanning it in the Sham Cash app fills in the
/// receiving account, so nobody has to type a 32-character code.
class ShamCashQr extends StatelessWidget {
  final double width;
  const ShamCashQr({super.key, this.width = 220});

  static const asset = 'assets/images/sham_cash_qr.png';

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Image.asset(
        asset,
        width: width,
        fit: BoxFit.fitWidth,
        // A missing/broken asset must never break the payment screen.
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
  }
}

Future<void> showShamCashQrDialog(
  BuildContext context, {
  required String title,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            const ShamCashQr(width: 280),
          ],
        ),
      ),
    ),
  );
}
