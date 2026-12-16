import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme/theme.dart';

/// The Disc: a solid circle that fills like a pie as he plays.
///
/// [reveal] is how much of the disc is filled, clockwise from twelve (0–1).
/// With [hollowRest] the rest shows as an outline, so progress reads in
/// greyscale by shape alone.
class Burn extends StatelessWidget {
  const Burn({
    super.key,
    required this.size,
    this.color = Inks.ink,
    this.reveal = 1,
    this.hollowRest = false,
    this.semanticLabel,
  });

  final double size;
  final Color color;
  final double reveal;
  final bool hollowRest;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.square(size),
          painter: BurnPainter(
            color: color,
            reveal: reveal,
            hollowRest: hollowRest,
          ),
        ),
      ),
    );
  }
}

/// A disc that fills in stepped frames, for waits we cannot measure
/// (making his voice). Holds still at half when motion is reduced.
class FillingBurn extends StatefulWidget {
  const FillingBurn({super.key, required this.size, this.color = Inks.ink});

  final double size;
  final Color color;

  @override
  State<FillingBurn> createState() => _FillingBurnState();
}

class _FillingBurnState extends State<FillingBurn>
    with SingleTickerProviderStateMixin {
  static const _steps = 12;
  late final Ticker _ticker = createTicker(_tick);
  int _step = 0;
  Duration _last = Duration.zero;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (reduced && _ticker.isActive) _ticker.stop();
    if (!reduced && !_ticker.isActive) _ticker.start();
  }

  void _tick(Duration elapsed) {
    if (elapsed - _last < const Duration(milliseconds: 120)) return;
    _last = elapsed;
    setState(() => _step = (_step + 1) % (_steps + 1));
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Burn(
      size: widget.size,
      color: widget.color,
      reveal: reduced ? 0.5 : _step / _steps,
      hollowRest: true,
    );
  }
}

class BurnPainter extends CustomPainter {
  BurnPainter({required this.color, this.reveal = 1, this.hollowRest = false});

  final Color color;
  final double reveal;
  final bool hollowRest;

  @override
  void paint(Canvas canvas, Size size) {
    final half = size.shortestSide / 2;
    final center = size.center(Offset.zero);
    final stroke = max(1.5, half * 0.035);
    final r = half - stroke / 2;
    final rect = Rect.fromCircle(center: center, radius: r);
    final fill = Paint()..color = color;
    final ring = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final t = reveal.clamp(0.0, 1.0);
    if (hollowRest || t < 1) canvas.drawCircle(center, r, ring);
    if (t >= 1) {
      canvas.drawCircle(center, r, fill);
    } else if (t > 0) {
      // A pie that sweeps clockwise from twelve, like a record turning.
      canvas.drawArc(rect, -pi / 2, 2 * pi * t, true, fill);
    }
  }

  @override
  bool shouldRepaint(BurnPainter old) =>
      old.color != color ||
      old.reveal != reveal ||
      old.hollowRest != hollowRest;
}
