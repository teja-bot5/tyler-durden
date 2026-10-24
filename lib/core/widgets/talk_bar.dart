import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'stencil.dart';

/// The biggest thing on Home: stock fill, square, stencil label, blood dot.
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
        color: Inks.stock,
        shape: const RoundedRectangleBorder(),
        child: InkWell(
          onTap: onTap,
          splashFactory: NoSplash.splashFactory,
          highlightColor: Inks.aged1,
          child: const SizedBox(
            height: Sizes.talkBar,
            width: double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _RecordDot(),
                SizedBox(width: Space.s12),
                Flexible(child: Stencil('Talk to him', maxLines: 1)),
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
        decoration: BoxDecoration(color: Inks.blood, shape: BoxShape.circle),
      ),
    );
  }
}
