import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'stencil.dart';

/// The tape grows with the font scale only this far, so it never buries
/// the slips it is laid across.
const tapeMaxTextScale = 1.3;

/// The Tape: a soap strip at −4° carrying his first-person line.
/// Never placed over a control; it ignores touches.
///
/// When [line] changes it slaps down in two stepped frames, unless motion is
/// reduced.
class Tape extends StatefulWidget {
  const Tape({super.key, required this.line});

  final String line;

  @override
  State<Tape> createState() => _TapeState();
}

class _TapeState extends State<Tape> with SingleTickerProviderStateMixin {
  late final AnimationController _slap = AnimationController(
    vsync: this,
    duration: Motion.tapeSlap,
    value: 1,
  );

  @override
  void didUpdateWidget(Tape old) {
    super.didUpdateWidget(old);
    if (old.line != widget.line && !MediaQuery.disableAnimationsOf(context)) {
      _slap.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _slap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Semantics(
        label: widget.line,
        excludeSemantics: true,
        child: AnimatedBuilder(
          animation: _slap,
          builder: (context, child) {
            // Two frames: lifted and large, then down.
            final scale = _slap.value < 0.5 ? 1.12 : 1.0;
            return Transform.rotate(
              angle: Sizes.tapeAngleDegrees * pi / 180,
              child: Transform.scale(scale: scale, child: child),
            );
          },
          child: ColoredBox(
            color: Inks.soap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.s16,
                vertical: Space.s8,
              ),
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: tapeMaxTextScale,
                // One line always: a long count shrinks to fit rather than
                // breaking "OF / THESE." across two rows.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Stencil(widget.line, maxLines: 1),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
