import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Your player's control: a stock disc with play or pause.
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
      child: Material(
        color: Inks.stock,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: Space.s72,
            child: Icon(
              playing ? Icons.pause : Icons.play_arrow,
              color: Inks.toner,
              size: Space.s32,
            ),
          ),
        ),
      ),
    );
  }
}
