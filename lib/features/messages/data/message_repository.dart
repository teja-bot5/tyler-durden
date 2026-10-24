import 'package:drift/drift.dart';

import 'database.dart';

export 'database.dart';

/// Owns every read and write of messages.
class MessageRepository {
  MessageRepository(this._db);

  final AppDatabase _db;

  /// Newest first.
  Stream<List<Message>> watchAll() {
    final query = _db.select(_db.messages)
      ..orderBy([(m) => OrderingTerm.desc(m.createdAt)]);
    return query.watch();
  }

  Stream<Message?> watch(String id) {
    return (_db.select(
      _db.messages,
    )..where((m) => m.id.equals(id))).watchSingleOrNull();
  }

  Future<Message?> get(String id) {
    return (_db.select(
      _db.messages,
    )..where((m) => m.id.equals(id))).getSingleOrNull();
  }

  Future<List<Message>> all() => _db.select(_db.messages).get();

  /// Inserts a new row, or puts a deleted one back exactly as it was.
  Future<void> put(Message message) {
    return _db.into(_db.messages).insertOnConflictUpdate(message);
  }

  Future<void> update(String id, MessagesCompanion changes) {
    return (_db.update(
      _db.messages,
    )..where((m) => m.id.equals(id))).write(changes);
  }

  Future<void> delete(String id) {
    return (_db.delete(_db.messages)..where((m) => m.id.equals(id))).go();
  }

  /// Rows whose voice was still being made when the app last closed.
  Future<List<Message>> pendingVoice() {
    return (_db.select(
      _db.messages,
    )..where((m) => m.voiceStatus.equalsValue(VoiceStatus.pending))).get();
  }

  /// Rows he is still holding: set to come back and not yet back.
  Future<List<Message>> holding() {
    return (_db.select(_db.messages)..where(
          (m) =>
              m.deliveryMode.equalsValue(DeliveryMode.keep).not() &
              m.deliveredAt.isNull(),
        ))
        .get();
  }
}
