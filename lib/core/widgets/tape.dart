import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'brut.dart';

/// His line grows with the font scale only this far, so it never buries
/// the slips below it.
const tapeMaxTextScale = 1.3;

/// What he says on Home: an ink block with an acid shadow, his line in
/// expanded capitals with the numbers lit in acid. It ignores touches.
///
/// When [line] changes it lands in two stepped frames, unless motion is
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
    final words = widget.line.toUpperCase();
    final spans = <TextSpan>[];
    words.splitMapJoin(
      RegExp(r'\d+'),
      onMatch: (m) {
        spans.add(
          TextSpan(
            text: m[0],
            style: const TextStyle(color: Inks.acid),
          ),
        );
        return '';
      },
      onNonMatch: (t) {
        spans.add(TextSpan(text: t));
        return '';
      },
    );
    return IgnorePointer(
      child: Semantics(
        label: widget.line.replaceAll('\n', ' '),
        excludeSemantics: true,
        child: AnimatedBuilder(
          animation: _slap,
          builder: (context, child) {
            // Two frames: lifted off the page, then down.
            final up = _slap.value < 0.5;
            return Transform.translate(
              offset: Offset(0, up ? -Space.s8 : 0),
              child: child,
            );
          },
          child: Brut(
            color: Inks.ink,
            shadow: Inks.acid,
            padding: const EdgeInsets.fromLTRB(
              Space.s16,
              Space.s12,
              Space.s16,
              Space.s16,
            ),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: tapeMaxTextScale,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '● HE SAYS',
                    style: TylerType.label.copyWith(color: Inks.acid),
                  ),
                  const SizedBox(height: Space.s8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text.rich(
                      TextSpan(children: spans),
                      style: TylerType.display.copyWith(
                        color: Inks.paper,
                        fontSize: 26,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
