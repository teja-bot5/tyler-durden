import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tyler/core/haptics/haptics.dart';
import 'package:tyler/features/messages/data/message_repository.dart';
import 'package:tyler/features/messages/domain/message_actions.dart';
import 'package:tyler/features/settings/data/settings_repository.dart';
import 'package:tyler/features/voice/data/elevenlabs_client.dart';
import 'package:tyler/features/voice/domain/voice_pipeline.dart';

import '../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late MessageRepository repo;
  late FakeNotificationService notifications;
  late SettingsRepository settings;
  late MessageActions actions;
  var now = DateTime(2026, 10, 13, 21, 40);
  final landed = <String>[];

  setUp(() {
    now = DateTime(2026, 10, 13, 21, 40);
    db = AppDatabase(NativeDatabase.memory());
    repo = MessageRepository(db);
    notifications = FakeNotificationService();
    settings = SettingsRepository(MemorySecretStore());
    landed.clear();
    actions = MessageActions(
      messages: repo,
      notifications: notifications,
      voice: VoicePipeline(
        messages: repo,
        settings: settings,
        client: ElevenLabsClient(
          MockClient((_) async => http.Response('', 500)),
        ),
        audioDir: () async => throw UnimplementedError(),
      ),
      settings: settings,
      haptics: const Haptics(),
      clock: () => now,
      random: Random(1),
      onLanded: landed.add,
      onPermissionsChanged: () {},
    );
  });

  tearDown(() async {
    await pumpEventQueue();
    await db.close();
  });

  test(
    'keep with "Just keep it" schedules nothing; voice goes offline',
    () async {
      final m = await actions.keep(
        const Draft.text(id: 'a', text: 'hello'),
        const KeepIt(),
      );
      expect(m.deliveryMode, DeliveryMode.keep);
      expect(notifications.scheduled, isEmpty);
      expect(landed, ['a']);
      await pumpEventQueue();
      expect((await repo.get('a'))!.voiceStatus, VoiceStatus.offline);
    },
  );

  test('"Pick a time" schedules exactly then; asks permissions', () async {
    final at = now.add(const Duration(minutes: 2));
    final m = await actions.keep(
      const Draft.text(id: 'a', text: 'hello'),
      AtTime(at),
    );
    expect(notifications.scheduled[m.notificationId]!.deliverAt, at);
    expect(notifications.notificationRequests, 1);
    expect(notifications.exactRequests, 0);
  });

  test('exact alarms refused: asked once, ever', () async {
    notifications.exact = false;
    await actions.keep(
      const Draft.text(id: 'a', text: '1'),
      const LetHimDecide(3),
    );
    await actions.keep(
      const Draft.text(id: 'b', text: '2'),
      const LetHimDecide(3),
    );
    expect(notifications.exactRequests, 1);
    expect(notifications.scheduled.length, 2);
  });

  test(
    '"Let him decide" stores the window and a deliverAt inside it',
    () async {
      final m = await actions.keep(
        const Draft.text(id: 'a', text: 'hello'),
        const LetHimDecide(3),
      );
      expect(m.windowDays, 3);
      expect(m.deliverAt!.isAfter(now.add(const Duration(hours: 12))), isTrue);
    },
  );

  test('delete cancels; undo brings back the row and the schedule', () async {
    final m = await actions.keep(
      const Draft.text(id: 'a', text: 'hello'),
      AtTime(now.add(const Duration(days: 1))),
    );
    final snapshot = await actions.delete('a');
    expect(await repo.get('a'), isNull);
    expect(notifications.cancelled, [m.notificationId]);
    expect(notifications.scheduled, isEmpty);

    await actions.undoDelete(snapshot!);
    expect(await repo.get('a'), isNotNull);
    expect(notifications.scheduled[m.notificationId]!.id, 'a');
  });

  test('reschedule cancels the old notification first', () async {
    final m = await actions.keep(
      const Draft.text(id: 'a', text: 'hello'),
      AtTime(now.add(const Duration(days: 1))),
    );
    await actions.reschedule('a', const KeepIt());
    expect(notifications.cancelled, [m.notificationId]);
    expect(notifications.scheduled, isEmpty);
    expect((await repo.get('a'))!.deliveryMode, DeliveryMode.keep);
  });

  test(
    'reconcile marks passed ones as back and re-registers the rest',
    () async {
      await actions.keep(
        const Draft.text(id: 'soon', text: '1'),
        AtTime(now.add(const Duration(minutes: 1))),
      );
      await actions.keep(
        const Draft.text(id: 'later', text: '2'),
        AtTime(now.add(const Duration(days: 2))),
      );
      notifications.scheduled.clear();
      now = now.add(const Duration(hours: 1));
      await actions.reconcile();
      expect((await repo.get('soon'))!.deliveredAt, isNotNull);
      expect((await repo.get('later'))!.deliveredAt, isNull);
      expect(notifications.scheduled.values.map((m) => m.id), ['later']);
    },
  );

  test('markArrived sets deliveredAt once and cancels', () async {
    await actions.keep(
      const Draft.text(id: 'a', text: '1'),
      AtTime(now.add(const Duration(minutes: 1))),
    );
    await actions.markArrived('a');
    final first = (await repo.get('a'))!.deliveredAt;
    now = now.add(const Duration(hours: 1));
    await actions.markArrived('a');
    expect((await repo.get('a'))!.deliveredAt, first);
  });
}
