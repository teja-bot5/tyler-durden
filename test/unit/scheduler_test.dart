import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tyler/features/delivery/domain/scheduler.dart';

void main() {
  group('pickDeliverAt', () {
    test(
      '1,000 draws with a 3-day window land inside it, never 23:00–08:00',
      () {
        final random = Random(42);
        final now = DateTime(2026, 10, 13, 21, 40);
        final earliest = now.add(const Duration(hours: 12));
        final latest = DateTime(2026, 10, 16, 21, 40);
        for (var i = 0; i < 1000; i++) {
          final at = pickDeliverAt(now: now, windowDays: 3, random: random);
          expect(
            at.isBefore(earliest),
            isFalse,
            reason: '$at before $earliest',
          );
          expect(at.isAfter(latest), isFalse, reason: '$at after $latest');
          expect(isQuiet(at), isFalse, reason: '$at is in quiet hours');
        }
      },
    );

    for (final days in decideWindows) {
      test(
        '$days-day window: bounds and quiet hours from many start times',
        () {
          final random = Random(days);
          for (var h = 0; h < 24; h++) {
            final now = DateTime(2026, 3, 1, h, 17);
            final latest = DateTime(2026, 3, 1 + days, h, 17);
            for (var i = 0; i < 50; i++) {
              final at = pickDeliverAt(
                now: now,
                windowDays: days,
                random: random,
              );
              expect(at.difference(now) >= minimumHold, isTrue);
              expect(at.isAfter(latest), isFalse);
              expect(isQuiet(at), isFalse);
            }
          }
        },
      );
    }

    test('a quiet-hours draw moves to the next allowed day', () {
      // nextDouble 0 → exactly now + 12h = 03:00, inside quiet hours.
      final now = DateTime(2026, 10, 13, 15);
      final at = pickDeliverAt(now: now, windowDays: 7, random: _Fixed(0));
      expect(at.year, 2026);
      expect(at.month, 10);
      expect(at.day, 14);
      expect(at.hour, 8);
      expect(at.minute, 0);
    });

    test('a draw after 23:00 moves to 08:00–22:59 the following day', () {
      // Draws that land at 23:30 roll over to the next day.
      final now = DateTime(2026, 10, 13, 11, 30);
      final at = pickDeliverAt(now: now, windowDays: 3, random: _Fixed(0));
      expect(at, DateTime(2026, 10, 14, 8));
    });

    test('stays inside the window when the next day would leave it', () {
      // The last moment of the window falls at 02:00, quiet. The next day is
      // outside the window, so he picks earlier on the last allowed day.
      final now = DateTime(2026, 10, 13, 2);
      final at = pickDeliverAt(now: now, windowDays: 3, random: _Fixed(0.9999));
      expect(at.isAfter(DateTime(2026, 10, 16, 2)), isFalse);
      expect(isQuiet(at), isFalse);
      expect(at.day, 15);
    });

    test('works across a DST change on local wall-clock fields', () {
      final random = Random(7);
      // Europe's spring-forward weekend; any zone is fine, fields are local.
      final now = DateTime(2026, 3, 27, 22);
      for (var i = 0; i < 500; i++) {
        final at = pickDeliverAt(now: now, windowDays: 3, random: random);
        expect(isQuiet(at), isFalse);
        expect(at.isAfter(DateTime(2026, 3, 30, 22)), isFalse);
      }
    });
  });
}

/// A Random that always returns the same draw.
class _Fixed implements Random {
  _Fixed(this.value);
  final double value;

  @override
  double nextDouble() => value;

  @override
  int nextInt(int max) => (value * max).floor().clamp(0, max - 1);

  @override
  bool nextBool() => value >= 0.5;
}
