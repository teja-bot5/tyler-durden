import 'package:flutter/painting.dart';

/// The inks. One colour world: graphite, bone, and his signal red.
///
/// References: a field recorder's dark body and keys (Braun TG 60, TE TP-7)
/// and the red dot-matrix of a departure board. Nothing else goes on screen.
abstract final class Inks {
  /// Graphite. The ground everywhere; text on light tiles.
  static const ink = Color(0xFF0E0F11);

  /// The one raised surface on graphite: his display, menus, sheets.
  static const panel = Color(0xFF1A1B1F);

  /// Hairlines and dividers on graphite.
  static const line = Color(0xFF2E3036);

  /// Bone. Your words on graphite, primary keys, kept tiles.
  static const bone = Color(0xFFECE8DE);

  /// Bone pressed.
  static const pressed = Color(0xFFD5D0C3);

  /// Quiet text on graphite: dates, counters, hints. 6.9:1 on ink.
  static const dim = Color(0xFF9A9DA5);

  /// His signal red: his dot-matrix words, the record dot, the strike, and
  /// the tile of a message that came back. 5.7:1 on ink.
  static const signal = Color(0xFFFF4458);

  /// The dim red an LED leaves behind: the ghost pass under his Shout.
  /// Decoration only, never text.
  static const ghost = Color(0xFF4A1A22);

  /// Lilac: the tile of a message he is holding.
  static const held = Color(0xFFC9C1EE);
}
