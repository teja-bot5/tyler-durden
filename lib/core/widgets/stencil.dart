import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// His words: Archivo Expanded Black, uppercase, always.
class Stencil extends StatelessWidget {
  const Stencil(
    this.text, {
    super.key,
    this.style = TylerType.display,
    this.color = Inks.ink,
    this.maxLines,
    this.textAlign,
  });

  final String text;
  final TextStyle style;
  final Color color;
  final int? maxLines;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: style.copyWith(color: color),
      maxLines: maxLines,
      textAlign: textAlign,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}
