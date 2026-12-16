import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// His Shout on Arrival: huge expanded capitals on night, the closing full
/// stop in acid.
///
/// [bloodVisible] lets the arrival land the acid stop one beat late.
class OverprintShout extends StatelessWidget {
  const OverprintShout(this.text, {super.key, this.bloodVisible = true});

  final String text;
  final bool bloodVisible;

  @override
  Widget build(BuildContext context) {
    final words = text.toUpperCase();
    final ends = words.endsWith('.');
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15);
    return Semantics(
      header: true,
      label: text,
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          style: TylerType.shout,
          children: [
            TextSpan(text: ends ? words.substring(0, words.length - 1) : words),
            if (ends)
              TextSpan(
                text: '.',
                style: TextStyle(
                  color: bloodVisible ? Inks.acid : Inks.ink,
                ),
              ),
          ],
        ),
        textScaler: scaler,
        maxLines: 3,
      ),
    );
  }
}
