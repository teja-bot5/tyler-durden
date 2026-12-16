import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// A block in your world: flat fill, a hard ink outline and an offset hard
/// shadow, no blur. [shadow] can be recoloured (on night, or to mark the
/// one thing that matters on a screen).
class Brut extends StatelessWidget {
  const Brut({
    super.key,
    required this.child,
    this.color = Inks.card,
    this.outline = Inks.ink,
    this.shadow = Inks.ink,
    this.radius = Radii.slip,
    this.padding,
    this.lift = Brutal.shadow,
  });

  final Widget child;
  final Color color;
  final Color outline;
  final Color shadow;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final double lift;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.all(Radius.circular(radius)),
        border: Border.all(color: outline, width: Brutal.border),
        boxShadow: [
          if (lift > 0)
            BoxShadow(color: shadow, offset: Offset(lift, lift)),
        ],
      ),
      child: padding == null ? child : Padding(padding: padding!, child: child),
    );
  }
}

/// A tight outlined tag in mono, the words as written.
class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.color = Inks.card});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.all(Radius.circular(Radii.chip)),
        border: Border.all(color: Inks.ink, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        child: Text(
          text,
          style: TylerType.label.copyWith(fontSize: 11.5, letterSpacing: 0),
        ),
      ),
    );
  }
}
