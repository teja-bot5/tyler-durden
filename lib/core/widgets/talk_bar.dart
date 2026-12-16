import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'stencil.dart';

/// The biggest thing on Home: the recorder's main key. Bone, rounded, his
/// dot-matrix label and the red record dot.
class TalkBar extends StatelessWidget {
  const TalkBar({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Talk to him. Record a voice message.',
      excludeSemantics: true,
      child: Material(
        color: Inks.bone,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(Radii.key)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashFactory: NoSplash.splashFactory,
          highlightColor: Inks.pressed,
          child: const SizedBox(
            height: Sizes.talkBar,
            width: double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _RecordDot(),
                SizedBox(width: Space.s12),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Stencil('Talk to him'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecordDot extends StatelessWidget {
  const _RecordDot();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: Sizes.recordDot,
      child: DecoratedBox(
        decoration: BoxDecoration(color: Inks.signal, shape: BoxShape.circle),
      ),
    );
  }
}
