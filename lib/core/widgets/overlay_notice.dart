import 'dart:async';

import 'package:flutter/material.dart';

import 'a11y.dart';

OverlayEntry? _entry;
Timer? _timer;

/// Short message drawn above everything, including modal bottom sheets
/// (a SnackBar would be painted behind the sheet and never seen).
void showOverlayNotice(BuildContext context, String message, Color color) {
  _dismiss();
  final entry = OverlayEntry(
    builder: (ctx) => Positioned(
      top: MediaQuery.of(ctx).padding.top + 12,
      left: 16,
      right: 16,
      child: Material(
        color: color,
        elevation: 6,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: _dismiss,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Text(message, style: const TextStyle(color: Colors.white)),
          ),
        ),
      ),
    ),
  );
  _entry = entry;
  Overlay.of(context, rootOverlay: true).insert(entry);
  _timer = Timer(const Duration(seconds: 5), _dismiss);
  announceForAccessibility(context, message);
}

void _dismiss() {
  _timer?.cancel();
  _timer = null;
  _entry?.remove();
  _entry = null;
}
