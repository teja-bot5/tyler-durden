import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'burn.dart';

/// True for the personal build: `--dart-define=TYLER_PORTRAIT=true`.
const portraitBuild = bool.fromEnvironment('TYLER_PORTRAIT');

/// The app's mark: your private portrait in the personal build, The Burn in
/// the public one.
class TylerMark extends StatelessWidget {
  const TylerMark({super.key, required this.size, this.color = Inks.stock});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (portraitBuild) {
      return ClipOval(
        child: Image.asset(
          'assets/private/portrait.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
          semanticLabel: 'Tyler',
          errorBuilder: (_, _, _) => Burn(size: size, color: color),
        ),
      );
    }
    return Burn(size: size, color: color, semanticLabel: 'Tyler');
  }
}
