import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// A quiet text action printed on paper or soap (toner ink, underlined).
class PaperTextButton extends StatelessWidget {
  const PaperTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = TylerType.body,
  });

  final String label;
  final VoidCallback onPressed;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: Inks.toner,
        textStyle: style.copyWith(decoration: TextDecoration.underline),
        padding: const EdgeInsets.symmetric(horizontal: Space.s8),
        minimumSize: const Size(Sizes.target, Sizes.target),
        overlayColor: Inks.toner,
      ),
      child: Text(label),
    );
  }
}
