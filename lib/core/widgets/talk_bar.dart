import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'brut.dart';
import 'stencil.dart';

/// The biggest thing on Home: an acid key with his capitals and the ink mic
/// square inside it. One key, one action.
class TalkBar extends StatelessWidget {
  const TalkBar({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Talk to him. Record a voice message.',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Brut(
          color: Inks.acid,
          radius: Radii.key,
          child: SizedBox(
            height: Sizes.talkBar,
            child: Padding(
              padding: const EdgeInsets.only(left: Space.s16, right: Space.s8),
              child: Row(
                children: [
                  const Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Stencil(
                        'Talk to him',
                        style: TylerType.display,
                      ),
                    ),
                  ),
                  const SizedBox(width: Space.s8),
                  SizedBox.square(
                    dimension: Space.s48 - Space.s4,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        color: Inks.ink,
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      child: Icon(Icons.mic, color: Inks.acid, size: 22),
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
