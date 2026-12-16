import 'package:flutter/painting.dart';

import 'inks.dart';

/// Type roles from DESIGN.md §3. You are always Courier, he is always stencil.
abstract final class TylerType {
  static const stencilFamily = 'BigShouldersStencilDisplay';
  static const courierFamily = 'CourierPrime';

  /// His line on Arrival only. 88sp+, uppercase.
  static const shout = TextStyle(
    fontFamily: stencilFamily,
    fontSize: 192,
    height: 0.84,
    fontWeight: FontWeight.w900,
    fontVariations: [FontVariation.weight(900)],
    color: Inks.toner,
  );

  /// His tape, his short lines, the Talk bar label.
  static const display = TextStyle(
    fontFamily: stencilFamily,
    fontSize: 32,
    height: 0.9,
    fontWeight: FontWeight.w800,
    fontVariations: [FontVariation.weight(800)],
    color: Inks.toner,
  );

  /// Larger display for his lines that stand alone.
  static final displayLarge = display.copyWith(fontSize: 48);

  /// Your message's first line in detail views.
  static const title = TextStyle(
    fontFamily: courierFamily,
    fontSize: 20,
    height: 1.25,
    fontWeight: FontWeight.w700,
    color: Inks.toner,
  );

  /// Your words everywhere.
  static const body = TextStyle(
    fontFamily: courierFamily,
    fontSize: 16,
    height: 1.45,
    fontWeight: FontWeight.w400,
    color: Inks.toner,
  );

  /// Your words shown large on Arrival when he has no voice for them.
  static final bodyLarge = body.copyWith(fontSize: 24, height: 1.35);

  /// Dates, durations, status. Sentence case.
  static const note = TextStyle(
    fontFamily: courierFamily,
    fontSize: 13,
    height: 1.35,
    fontWeight: FontWeight.w400,
    color: Inks.toner,
  );
}

/// Top-bar status and counters grow with the font scale only this far, so a
/// short label like "Kept for now" never stacks into one word per line.
/// Body text is never clamped.
const chromeMaxTextScale = 1.3;
