import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// A quiet underlined text action: ink on a tile, bone on graphite.
class PaperTextButton extends StatelessWidget {
  const PaperTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = TylerType.body,
    this.color = Inks.ink,
  });

  final String label;
  final VoidCallback onPressed;
  final TextStyle style;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color,
        textStyle: style.copyWith(decoration: TextDecoration.underline),
        padding: const EdgeInsets.symmetric(horizontal: Space.s8),
        minimumSize: const Size(Sizes.target, Sizes.target),
        overlayColor: color,
      ),
      child: Text(label),
    );
  }
}
