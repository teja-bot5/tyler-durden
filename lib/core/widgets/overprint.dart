import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// His Shout as a dot-matrix display: signal red dots over the dim ghost an
/// LED leaves behind, offset down-right, running off the right edge.
///
/// [bloodVisible] lets the Scan land the ghost pass one frame late.
class OverprintShout extends StatelessWidget {
  const OverprintShout(this.text, {super.key, this.bloodVisible = true});

  final String text;
  final bool bloodVisible;

  @override
  Widget build(BuildContext context) {
    final style = TylerType.shout;
    final words = text.toUpperCase();
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15);
    Widget pass(Color color) => Text(
      words,
      style: style.copyWith(color: color),
      softWrap: false,
      maxLines: 2,
      overflow: TextOverflow.clip,
      textScaler: scaler,
    );
    return Semantics(
      header: true,
      label: text,
      excludeSemantics: true,
      child: ClipRect(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(
                left: Sizes.overprintOffset,
                top: Sizes.overprintOffset,
              ),
              child: Opacity(
                opacity: bloodVisible ? 1 : 0,
                child: pass(Inks.ghost),
              ),
            ),
            pass(Inks.signal),
          ],
        ),
      ),
    );
  }
}
