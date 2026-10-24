import 'package:flutter/painting.dart';

/// The nine inks from DESIGN.md §3. Nothing else is allowed on screen.
abstract final class Inks {
  /// Base ground; his text on light grounds.
  static const toner = Color(0xFF0D0C0B);

  /// The one surface step on toner.
  static const smudge = Color(0xFF1C1A17);

  /// Paper; your slips; the only text colour on dark.
  static const stock = Color(0xFFE9E1CD);

  /// Slip 1–7 days old.
  static const aged1 = Color(0xFFDACFB4);

  /// Slip 8–30 days old.
  static const aged2 = Color(0xFFC9BC98);

  /// Slip older than 30 days.
  static const nicotine = Color(0xFFB8A66F);

  /// His ground (Arrival) and his tape. Nothing else.
  static const soap = Color(0xFFEFA0B4);

  /// Overprint pass, record dot, strike. Never text on dark.
  static const blood = Color(0xFF8A141C);

  /// Scan light and focus ring only. Never text.
  static const tube = Color(0xFFD6EBDD);
}
