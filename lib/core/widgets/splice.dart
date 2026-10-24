import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme/theme.dart';
import 'burn.dart';
import 'mark.dart';

/// The Splice, cold start only: two frames of the mark inverted, then black
/// while the burn grows dot by dot, then a hard cut. Tap skips. Skipped
/// entirely when motion is reduced.
class SpliceGate extends StatefulWidget {
  const SpliceGate({super.key, required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  State<SpliceGate> createState() => _SpliceGateState();
}

class _SpliceGateState extends State<SpliceGate>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  late bool _showing = widget.enabled;
  Duration _elapsed = Duration.zero;
  bool _started = false;

  static const _inverted = Duration(milliseconds: 84);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started || !_showing) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _showing = false;
    } else {
      unawaited(_ticker.start());
    }
  }

  void _tick(Duration elapsed) {
    if (elapsed >= Motion.splice) return _end();
    setState(() => _elapsed = elapsed);
  }

  void _end() {
    _ticker.stop();
    if (mounted) setState(() => _showing = false);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_showing) return widget.child;
    final inverted = _elapsed < _inverted;
    final grow =
        ((_elapsed - _inverted).inMilliseconds /
                (Motion.splice - _inverted).inMilliseconds)
            .clamp(0.0, 1.0);
    return Stack(
      textDirection: TextDirection.ltr,
      children: [
        widget.child,
        Positioned.fill(
          child: GestureDetector(
            onTap: _end,
            behavior: HitTestBehavior.opaque,
            child: ColoredBox(
              color: inverted ? Inks.stock : Inks.toner,
              child: Center(
                child: inverted
                    ? const TylerMark(size: Sizes.burnPlay, color: Inks.toner)
                    : Burn(
                        size: Sizes.burnPlay,
                        color: Inks.stock,
                        reveal: (grow * 12).floor() / 12,
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
