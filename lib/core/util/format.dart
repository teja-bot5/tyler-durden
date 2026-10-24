/// Small, locale-free formatters for dates and durations, in English.
abstract final class Fmt {
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec', //
  ];
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  /// "13 Oct".
  static String dayMonth(DateTime t) => '${t.day} ${_months[t.month - 1]}';

  /// "Mon".
  static String weekday(DateTime t) => _days[t.weekday - 1];

  /// "21:40".
  static String clock(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';

  /// "0:42" from milliseconds.
  static String duration(int ms) {
    final total = (ms / 1000).round();
    return '${total ~/ 60}:${_two(total % 60)}';
  }

  /// When he is coming back: "Mon 21:40" inside a week, "21 Nov 21:40" after.
  static String backAt(DateTime at, DateTime now) {
    final days = DateTime(
      at.year,
      at.month,
      at.day,
    ).difference(DateTime(now.year, now.month, now.day)).inDays;
    final day = days >= 0 && days < 7 ? weekday(at) : dayMonth(at);
    return '$day ${clock(at)}';
  }

  /// "3 days", "1 day", "5 hours", "a few minutes".
  static String span(Duration d) {
    if (d.inDays >= 1) return _plural(d.inDays, 'day');
    if (d.inHours >= 1) return _plural(d.inHours, 'hour');
    if (d.inMinutes >= 2) return _plural(d.inMinutes, 'minute');
    return 'a moment';
  }

  /// "in the evening" style part of day for an hour.
  static String partOfDay(DateTime t) {
    final h = t.hour;
    if (h < 5) return 'in the middle of the night';
    if (h < 12) return 'in the morning';
    if (h < 17) return 'in the afternoon';
    if (h < 21) return 'in the evening';
    return 'late at night';
  }

  static String _plural(int n, String unit) => '$n $unit${n == 1 ? '' : 's'}';

  static String _two(int n) => n.toString().padLeft(2, '0');
}
