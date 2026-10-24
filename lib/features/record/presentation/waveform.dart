import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Live input level as bars, newest on the right. Flat line when silent.
class Waveform extends StatelessWidget {
  const Waveform({super.key, required this.levels});

  final List<double> levels;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: const Size(double.infinity, Sizes.waveformHeight),
        painter: _WaveformPainter(levels),
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  _WaveformPainter(this.levels);

  final List<double> levels;

  static const _bar = 3.0;
  static const _gap = 3.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Inks.stock;
    final mid = size.height / 2;
    final slots = (size.width / (_bar + _gap)).floor();
    final shown = levels.length > slots
        ? levels.sublist(levels.length - slots)
        : levels;
    final start = size.width - shown.length * (_bar + _gap);
    canvas.drawRect(
      Rect.fromLTWH(0, mid - Sizes.hairline / 2, max(0, start), Sizes.hairline),
      paint,
    );
    for (var i = 0; i < shown.length; i++) {
      final h = max(Sizes.hairline * 2, shown[i] * size.height);
      canvas.drawRect(
        Rect.fromLTWH(start + i * (_bar + _gap), mid - h / 2, _bar, h),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_WaveformPainter old) => true;
}
