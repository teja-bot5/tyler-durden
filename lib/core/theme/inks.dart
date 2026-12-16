import 'package:flutter/painting.dart';

/// The inks. Your world is daylight paper with ink outlines and loud flat
/// blocks; his world (Arrival) is night. Each colour carries one meaning.
abstract final class Inks {
  /// Ink: text, outlines, hard shadows. And his night ground on Arrival.
  static const ink = Color(0xFF0B0B0B);

  /// Paper: the ground of your screens.
  static const paper = Color(0xFFF2F1EC);

  /// Card white: settled messages, inputs, secondary keys.
  static const card = Color(0xFFFFFFFF);

  /// Acid: the primary action, and a message that came back for you.
  static const acid = Color(0xFFDFFF4F);

  /// Periwinkle: a message he is holding.
  static const blue = Color(0xFF9DB0FF);

  /// Record red: the record key, the strike, deleting.
  static const rec = Color(0xFFFF5A6E);

  /// Quiet text on paper: dates, hints. 6.1:1 on paper.
  static const grey = Color(0xFF5E5E5A);

  /// Quiet text on night. 9.4:1 on ink.
  static const nightGrey = Color(0xFFB4B4AD);
}
