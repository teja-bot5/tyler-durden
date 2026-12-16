import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'brut.dart';

/// Your player's control: a round acid key with play or pause.
class PlayButton extends StatelessWidget {
  const PlayButton({super.key, required this.playing, required this.onTap});

  final bool playing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: playing ? 'Pause' : 'Play',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Brut(
          color: Inks.acid,
          radius: Space.s32,
          child: SizedBox.square(
            dimension: Space.s72 - Space.s12,
            child: Icon(
              playing ? Icons.pause : Icons.play_arrow,
              color: Inks.ink,
              size: Space.s32,
            ),
          ),
        ),
      ),
    );
  }
}
