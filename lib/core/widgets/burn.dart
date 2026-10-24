import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme/theme.dart';

/// The Burn: a stippled circle with a solid core and dots scattering out.
///
/// [reveal] is how many of the dots are printed, from the core outwards
/// (0–1). With [hollowRest] the dots not yet printed show as rings, so
/// progress reads in greyscale by shape alone.
class Burn extends StatelessWidget {
  const Burn({
    super.key,
    required this.size,
    this.color = Inks.toner,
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

/// A burn that fills dot by dot in stepped frames, for waits we cannot
/// measure (making his voice). Holds still at half when motion is reduced.
class FillingBurn extends StatefulWidget {
  const FillingBurn({super.key, required this.size, this.color = Inks.toner});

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

  /// Dots in unit space (-1..1), ordered from the core outwards.
  static final List<({Offset at, double r})> _dots = _stipple();

  static List<({Offset at, double r})> _stipple() {
    final random = Random(1999);
    final dots = <({Offset at, double r})>[];
    // Dense ring around the core, thinning towards the edge.
    while (dots.length < 150) {
      final d = 0.34 + pow(random.nextDouble(), 1.6) * 0.42;
      final a = random.nextDouble() * 2 * pi;
      dots.add((at: Offset(cos(a) * d, sin(a) * d), r: 0.045 - d * 0.03));
    }
    // Scatter: fewer, finer dots flung out past the circle.
    while (dots.length < 200) {
      final d = 0.78 + random.nextDouble() * 0.2;
      final a = random.nextDouble() * 2 * pi;
      dots.add((at: Offset(cos(a) * d, sin(a) * d), r: 0.016));
    }
    dots.sort((x, y) => x.at.distance.compareTo(y.at.distance));
    return dots;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final half = size.shortestSide / 2;
    final center = size.center(Offset.zero);
    final solid = Paint()..color = color;
    final ring = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(0.6, half * 0.008);

    canvas.drawCircle(center, half * 0.3, solid);
    final shown = (_dots.length * reveal.clamp(0, 1)).round();
    for (var i = 0; i < _dots.length; i++) {
      final dot = _dots[i];
      final at = center + dot.at * half;
      final r = max(0.8, dot.r * half);
      if (i < shown) {
        canvas.drawCircle(at, r, solid);
      } else if (hollowRest) {
        canvas.drawCircle(at, r, ring);
      }
    }
  }

  @override
  bool shouldRepaint(BurnPainter old) =>
      old.color != color ||
      old.reveal != reveal ||
      old.hollowRest != hollowRest;
}
