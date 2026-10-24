import 'package:drift/drift.dart';

import '../domain/message_enums.dart';

export '../domain/message_enums.dart';

part 'database.g.dart';

/// The one table (SPEC.md → Data model). The SQL column `text` is exposed in
/// Dart as `body`, because `text` is taken by drift's column builder.
@DataClassName('Message')
class Messages extends Table {
  TextColumn get id => text()();
  TextColumn get kind => textEnum<MessageKind>()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get body => text().named('text').nullable()();
  TextColumn get originalAudioPath => text().nullable()();
  IntColumn get durationMs => integer().nullable()();
  TextColumn get tylerAudioPath => text().nullable()();
  TextColumn get voiceStatus =>
      textEnum<VoiceStatus>().withDefault(const Constant('none'))();
  TextColumn get voiceError => text().nullable()();
  TextColumn get deliveryMode =>
      textEnum<DeliveryMode>().withDefault(const Constant('keep'))();
  IntColumn get windowDays => integer().nullable()();
  DateTimeColumn get deliverAt => dateTime().nullable()();
  IntColumn get notificationId => integer().nullable()();
  DateTimeColumn get deliveredAt => dateTime().nullable()();
  TextColumn get outcome => textEnum<Outcome>().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [Messages])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;
}
