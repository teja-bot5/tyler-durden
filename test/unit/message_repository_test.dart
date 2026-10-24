import 'package:drift/native.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyler/features/messages/data/message_repository.dart';

Message _m(
  String id,
  DateTime createdAt, {
  DeliveryMode mode = DeliveryMode.keep,
}) => Message(
  id: id,
  kind: MessageKind.text,
  createdAt: createdAt,
  body: 'words $id',
  voiceStatus: VoiceStatus.none,
  deliveryMode: mode,
);

void main() {
  late AppDatabase db;
  late MessageRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = MessageRepository(db);
  });

  tearDown(() => db.close());

  test('watchAll is newest first', () async {
    await repo.put(_m('old', DateTime(2026, 1, 1)));
    await repo.put(_m('new', DateTime(2026, 2, 1)));
    final list = await repo.watchAll().first;
    expect(list.map((m) => m.id), ['new', 'old']);
  });

  test('update changes only given fields; text column round-trips', () async {
    await repo.put(_m('a', DateTime(2026, 1, 1)));
    await repo.update(
      'a',
      const MessagesCompanion(voiceStatus: Value(VoiceStatus.ready)),
    );
    final a = await repo.get('a');
    expect(a!.voiceStatus, VoiceStatus.ready);
    expect(a.body, 'words a');
  });

  test('delete then put restores the row exactly', () async {
    final original = _m('a', DateTime(2026, 1, 1), mode: DeliveryMode.exact)
        .copyWith(
          deliverAt: Value(DateTime(2026, 1, 3)),
          notificationId: const Value(9),
        );
    await repo.put(original);
    await repo.delete('a');
    expect(await repo.get('a'), isNull);
    await repo.put(original);
    expect(await repo.get('a'), original);
  });

  test('holding and pendingVoice queries', () async {
    await repo.put(_m('kept', DateTime(2026, 1, 1)));
    await repo.put(_m('held', DateTime(2026, 1, 2), mode: DeliveryMode.random));
    await repo.put(
      _m(
        'back',
        DateTime(2026, 1, 3),
        mode: DeliveryMode.exact,
      ).copyWith(deliveredAt: Value(DateTime(2026, 1, 4))),
    );
    await repo.put(
      _m('p', DateTime(2026, 1, 5)).copyWith(voiceStatus: VoiceStatus.pending),
    );
    expect((await repo.holding()).map((m) => m.id), ['held']);
    expect((await repo.pendingVoice()).map((m) => m.id), ['p']);
  });
}
