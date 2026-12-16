import 'package:flutter/painting.dart';

import 'inks.dart';

/// Type roles. He shouts in Archivo Expanded Black, always uppercase. You
/// write in Archivo. Labels, dates and counters are IBM Plex Mono.
abstract final class TylerType {
  static const hisFamily = 'ArchivoExpanded';
  static const yoursFamily = 'Archivo';
  static const monoFamily = 'PlexMono';

  /// His line on Arrival only.
  static const shout = TextStyle(
    fontFamily: hisFamily,
    fontSize: 76,
    height: 0.88,
    fontWeight: FontWeight.w900,
    letterSpacing: -2,
    color: Inks.paper,
  );

  /// His short lines, key labels, the wordmark.
  static const display = TextStyle(
    fontFamily: hisFamily,
    fontSize: 24,
    height: 0.98,
    fontWeight: FontWeight.w900,
    letterSpacing: -0.4,
    color: Inks.ink,
  );

  /// Larger display for his lines that stand alone.
  static final displayLarge = display.copyWith(
    fontSize: 40,
    height: 0.92,
    letterSpacing: -1,
  );

  /// Your message's first line in detail views.
  static const title = TextStyle(
    fontFamily: yoursFamily,
    fontSize: 25,
    height: 1.12,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    color: Inks.ink,
  );

  /// Your words everywhere.
  static const body = TextStyle(
    fontFamily: yoursFamily,
    fontSize: 16,
    height: 1.35,
    fontWeight: FontWeight.w500,
    color: Inks.ink,
  );

  /// Your words shown large on Arrival when he has no voice for them.
  static final bodyLarge = body.copyWith(
    fontSize: 24,
    height: 1.18,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
  );

  /// Dates, durations, status, hints.
  static const note = TextStyle(
    fontFamily: monoFamily,
    fontSize: 12,
    height: 1.4,
    fontWeight: FontWeight.w500,
    color: Inks.ink,
  );

  /// Small uppercase tags: write the words in capitals.
  static const label = TextStyle(
    fontFamily: monoFamily,
    fontSize: 10.5,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
    color: Inks.ink,
  );
}

/// Top-bar status and counters grow with the font scale only this far, so a
/// short label like "Kept for now" never stacks into one word per line.
/// Body text is never clamped.
const chromeMaxTextScale = 1.3;
