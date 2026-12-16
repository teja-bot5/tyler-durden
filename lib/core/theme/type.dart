import 'package:flutter/painting.dart';

import 'inks.dart';

/// Type roles. You are always Schibsted Grotesk; he is always Doto, the
/// dot-matrix of a recorder's display talking back.
abstract final class TylerType {
  static const hisFamily = 'Doto';
  static const yoursFamily = 'SchibstedGrotesk';

  /// His line on Arrival only. Uppercase, crops off the right edge.
  static const shout = TextStyle(
    fontFamily: hisFamily,
    fontSize: 104,
    height: 0.92,
    fontWeight: FontWeight.w900,
    letterSpacing: -6,
    color: Inks.signal,
  );

  /// His display strip, his short lines, key labels, counters.
  static const display = TextStyle(
    fontFamily: hisFamily,
    fontSize: 30,
    height: 1.0,
    fontWeight: FontWeight.w900,
    letterSpacing: -1,
    color: Inks.ink,
  );

  /// Larger display for his lines that stand alone.
  static final displayLarge = display.copyWith(fontSize: 44, letterSpacing: -2);

  /// Your message's first line in detail views.
  static const title = TextStyle(
    fontFamily: yoursFamily,
    fontSize: 24,
    height: 1.15,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.4,
    color: Inks.ink,
  );

  /// Your words everywhere.
  static const body = TextStyle(
    fontFamily: yoursFamily,
    fontSize: 16,
    height: 1.4,
    fontWeight: FontWeight.w500,
    color: Inks.ink,
  );

  /// Your words shown large on Arrival when he has no voice for them.
  static final bodyLarge = body.copyWith(
    fontSize: 28,
    height: 1.15,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
  );

  /// Dates, durations, status. Sentence case.
  static const note = TextStyle(
    fontFamily: yoursFamily,
    fontSize: 13,
    height: 1.35,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    color: Inks.ink,
  );
}

/// Top-bar status and counters grow with the font scale only this far, so a
/// short label like "Kept for now" never stacks into one word per line.
/// Body text is never clamped.
const chromeMaxTextScale = 1.3;
