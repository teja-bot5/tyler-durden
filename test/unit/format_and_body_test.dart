import 'package:flutter_test/flutter_test.dart';
import 'package:tyler/core/util/format.dart';
import 'package:tyler/core/util/ids.dart';
import 'package:tyler/features/delivery/domain/notification_body.dart';
import 'package:tyler/features/messages/data/database.dart';

Message _message({
  MessageKind kind = MessageKind.voice,
  int? durationMs = 42000,
  String? body,
}) => Message(
  id: 'a',
  kind: kind,
  createdAt: DateTime(2026, 10, 13, 21, 40),
  body: body,
  durationMs: durationMs,
  voiceStatus: VoiceStatus.none,
  deliveryMode: DeliveryMode.random,
);

void main() {
  group('notificationBody', () {
    test('voice: date and duration', () {
      expect(
        notificationBody(_message()),
        'He has something from 13 Oct. 0:42.',
      );
    });

    test('text: date only', () {
      expect(
        notificationBody(
          _message(kind: MessageKind.text, durationMs: null, body: 'secret'),
        ),
        'He has something from 13 Oct.',
      );
    });

    test('never contains the message content', () {
      final body = notificationBody(
        _message(kind: MessageKind.text, body: 'quit the job'),
      );
      expect(body.contains('quit'), isFalse);
      expect(notificationTitle, 'Tyler');
    });
  });

  group('Fmt', () {
    test('durations', () {
      expect(Fmt.duration(0), '0:00');
      expect(Fmt.duration(42000), '0:42');
      expect(Fmt.duration(120000), '2:00');
      expect(Fmt.duration(61499), '1:01');
    });

    test('backAt uses the weekday inside a week', () {
      final now = DateTime(2026, 10, 14, 9);
      expect(Fmt.backAt(DateTime(2026, 10, 19, 21, 40), now), 'Mon 21:40');
      expect(Fmt.backAt(DateTime(2026, 11, 21, 8, 5), now), '21 Nov 08:05');
    });
  });

  test('notification ids are stable, positive and 31-bit', () {
    final a = notificationIdFor('6f1c2a7e-0000-4000-8000-000000000000');
    expect(a, notificationIdFor('6f1c2a7e-0000-4000-8000-000000000000'));
    expect(a, isNot(notificationIdFor('6f1c2a7e-0000-4000-8000-000000000001')));
    expect(a >= 0 && a <= 0x7FFFFFFF, isTrue);
  });
}
