import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// The Overprint and the Crop: his Shout printed twice, the second pass in
/// blood 4dp down-right, running off the right edge mid-letter.
///
/// [bloodVisible] lets the Scan land the blood pass one frame late.
class OverprintShout extends StatelessWidget {
  const OverprintShout(this.text, {super.key, this.bloodVisible = true});

  final String text;
  final bool bloodVisible;

  @override
  Widget build(BuildContext context) {
    final style = TylerType.shout;
    final words = text.toUpperCase();
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.5);
    Widget pass(Color color) => Text(
      words,
      style: style.copyWith(color: color),
      softWrap: false,
      maxLines: 2,
      overflow: TextOverflow.visible,
      textScaler: scaler,
    );
    return Semantics(
      header: true,
      label: text,
      excludeSemantics: true,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          maxWidth: double.infinity,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  left: Sizes.overprintOffset,
                  top: Sizes.overprintOffset,
                ),
                child: Opacity(
                  opacity: bloodVisible ? 1 : 0,
                  child: pass(Inks.blood),
                ),
              ),
              pass(Inks.toner),
            ],
          ),
        ),
      ),
    );
  }
}
