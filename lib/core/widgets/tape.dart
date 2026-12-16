import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'stencil.dart';

/// The tape grows with the font scale only this far, so it never buries
/// the slips it is laid across.
const tapeMaxTextScale = 1.3;

/// His display: a dark panel where his first-person line lights up in red
/// dot-matrix, like the screen on a field recorder. Never placed over a
/// control; it ignores touches.
///
/// When [line] changes it flickers on in two stepped frames, unless motion
/// is reduced.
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
        label: widget.line.replaceAll('\n', ' '),
        excludeSemantics: true,
        child: AnimatedBuilder(
          animation: _slap,
          builder: (context, child) {
            // Two frames: dark, then lit.
            return Opacity(opacity: _slap.value < 0.5 ? 0 : 1, child: child);
          },
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: Inks.panel,
              borderRadius: BorderRadius.all(Radius.circular(Radii.display)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.s16,
                vertical: Space.s16,
              ),
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: tapeMaxTextScale,
                // Two fixed rows: a long count shrinks to fit rather than
                // breaking a row in the wrong place.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Stencil(
                    widget.line,
                    style: TylerType.displayLarge,
                    color: Inks.signal,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
