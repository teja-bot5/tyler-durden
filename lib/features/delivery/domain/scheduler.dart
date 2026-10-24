import 'dart:math';

/// Windows offered by "Let him decide".
const decideWindows = [3, 7, 14, 30];

/// He never comes back before this hour…
const quietEndHour = 8;

/// …or from this hour on.
const quietStartHour = 23;

/// The earliest he may come back after you hand it over.
const minimumHold = Duration(hours: 12);

/// Picks when he brings a message back for "Let him decide".
///
/// Uniformly random in `[now + 12h, now + windowDays]`, then moved out of
/// quiet hours (23:00–08:00) to a random minute between 08:00 and 22:59 on
/// the next allowed day, staying inside the window where possible. Works on
/// wall-clock local fields, so a DST change never lands him in quiet hours.
DateTime pickDeliverAt({
  required DateTime now,
  required int windowDays,
  required Random random,
}) {
  final start = now.add(minimumHold);
  final end = DateTime(
    now.year,
    now.month,
    now.day + windowDays,
    now.hour,
    now.minute,
    now.second,
  );
  final spanMs = end.difference(start).inMilliseconds;
  final candidate = start.add(
    Duration(milliseconds: (random.nextDouble() * spanMs).floor()),
  );
  if (!isQuiet(candidate)) return candidate;

  // The allowed day that follows the quiet stretch the candidate fell in.
  final next = candidate.hour >= quietStartHour
      ? DateTime(candidate.year, candidate.month, candidate.day + 1)
      : DateTime(candidate.year, candidate.month, candidate.day);
  final previous = DateTime(next.year, next.month, next.day - 1);

  return _randomMinuteWithin(next, start, end, random) ??
      _randomMinuteWithin(previous, start, end, random) ??
      DateTime(next.year, next.month, next.day, quietEndHour);
}

/// True between 23:00 and 07:59 local.
bool isQuiet(DateTime t) => t.hour >= quietStartHour || t.hour < quietEndHour;

/// A random whole minute between 08:00 and 22:59 on [day], clipped to
/// `[start, end]`. Null when that day has no allowed minute in the window.
DateTime? _randomMinuteWithin(
  DateTime day,
  DateTime start,
  DateTime end,
  Random random,
) {
  final open = DateTime(day.year, day.month, day.day, quietEndHour);
  final close = DateTime(day.year, day.month, day.day, quietStartHour - 1, 59);
  final from = open.isAfter(start) ? open : _ceilMinute(start);
  final to = close.isBefore(end) ? close : end;
  if (to.isBefore(from)) return null;
  final minutes = to.difference(from).inMinutes;
  final pick = random.nextInt(minutes + 1);
  return DateTime(
    from.year,
    from.month,
    from.day,
    from.hour,
    from.minute + pick,
  );
}

DateTime _ceilMinute(DateTime t) {
  final floor = DateTime(t.year, t.month, t.day, t.hour, t.minute);
  return floor == t ? floor : floor.add(const Duration(minutes: 1));
}
