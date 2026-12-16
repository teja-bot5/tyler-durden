import 'package:flutter/animation.dart';

/// Spacing scale 4 · 8 · 12 · 16 · 24 · 32 · 48 · 72 dp, outer margin 20dp.
abstract final class Space {
  static const s4 = 4.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s16 = 16.0;
  static const s24 = 24.0;
  static const s32 = 32.0;
  static const s48 = 48.0;
  static const s72 = 72.0;

  /// Outer margin.
  static const margin = 20.0;
}

/// Tiles are soft, keys a little firmer, his display the firmest.
abstract final class Radii {
  static const slip = 28.0;
  static const key = 20.0;
  static const display = 14.0;
  static const dialogTop = 28.0;
  static const his = 0.0;
}

/// Sizes of the fixed parts.
abstract final class Sizes {
  static const target = 48.0;
  static const recordControl = 96.0;
  static const talkBar = 76.0;
  static const recordDot = 18.0;
  static const markSmall = 32.0;
  static const burnPlay = 168.0;
  static const strike = 3.0;
  static const overprintOffset = 3.0;
  static const tapeAngleDegrees = -4.0;
  static const hairline = 1.0;
  static const waveformHeight = 120.0;
  static const slipStatusMark = 20.0;
  static const scanBar = 24.0;
}

/// The only motion values in the app.
abstract final class Motion {
  static const fade = Duration(milliseconds: 150);
  static const splice = Duration(milliseconds: 900);
  static const scan = Duration(milliseconds: 720);
  static const scanSettle = Duration(milliseconds: 200);
  static const scanFrames = 18;
  static const landing = Duration(milliseconds: 300);
  static const tapeSlap = Duration(milliseconds: 160);
  static const reducedFade = Duration(milliseconds: 200);
  static const undo = Duration(seconds: 5);

  /// M3 emphasized-decelerate, for your things.
  static const yours = Cubic(0.05, 0.7, 0.1, 1.0);
}
