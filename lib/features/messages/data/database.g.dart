// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $MessagesTable extends Messages with TableInfo<$MessagesTable, Message> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MessageKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MessageKind>($MessagesTable.$converterkind);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originalAudioPathMeta = const VerificationMeta(
    'originalAudioPath',
  );
  @override
  late final GeneratedColumn<String> originalAudioPath =
      GeneratedColumn<String>(
        'original_audio_path',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tylerAudioPathMeta = const VerificationMeta(
    'tylerAudioPath',
  );
  @override
  late final GeneratedColumn<String> tylerAudioPath = GeneratedColumn<String>(
    'tyler_audio_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<VoiceStatus, String> voiceStatus =
      GeneratedColumn<String>(
        'voice_status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('none'),
      ).withConverter<VoiceStatus>($MessagesTable.$convertervoiceStatus);
  static const VerificationMeta _voiceErrorMeta = const VerificationMeta(
    'voiceError',
  );
  @override
  late final GeneratedColumn<String> voiceError = GeneratedColumn<String>(
    'voice_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DeliveryMode, String>
  deliveryMode = GeneratedColumn<String>(
    'delivery_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('keep'),
  ).withConverter<DeliveryMode>($MessagesTable.$converterdeliveryMode);
  static const VerificationMeta _windowDaysMeta = const VerificationMeta(
    'windowDays',
  );
  @override
  late final GeneratedColumn<int> windowDays = GeneratedColumn<int>(
    'window_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deliverAtMeta = const VerificationMeta(
    'deliverAt',
  );
  @override
  late final GeneratedColumn<DateTime> deliverAt = GeneratedColumn<DateTime>(
    'deliver_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notificationIdMeta = const VerificationMeta(
    'notificationId',
  );
  @override
  late final GeneratedColumn<int> notificationId = GeneratedColumn<int>(
    'notification_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deliveredAtMeta = const VerificationMeta(
    'deliveredAt',
  );
  @override
  late final GeneratedColumn<DateTime> deliveredAt = GeneratedColumn<DateTime>(
    'delivered_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Outcome?, String> outcome =
      GeneratedColumn<String>(
        'outcome',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Outcome?>($MessagesTable.$converteroutcomen);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    createdAt,
    body,
    originalAudioPath,
    durationMs,
    tylerAudioPath,
    voiceStatus,
    voiceError,
    deliveryMode,
    windowDays,
    deliverAt,
    notificationId,
    deliveredAt,
    outcome,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<Message> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['text']!, _bodyMeta),
      );
    }
    if (data.containsKey('original_audio_path')) {
      context.handle(
        _originalAudioPathMeta,
        originalAudioPath.isAcceptableOrUnknown(
          data['original_audio_path']!,
          _originalAudioPathMeta,
        ),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('tyler_audio_path')) {
      context.handle(
        _tylerAudioPathMeta,
        tylerAudioPath.isAcceptableOrUnknown(
          data['tyler_audio_path']!,
          _tylerAudioPathMeta,
        ),
      );
    }
    if (data.containsKey('voice_error')) {
      context.handle(
        _voiceErrorMeta,
        voiceError.isAcceptableOrUnknown(data['voice_error']!, _voiceErrorMeta),
      );
    }
    if (data.containsKey('window_days')) {
      context.handle(
        _windowDaysMeta,
        windowDays.isAcceptableOrUnknown(data['window_days']!, _windowDaysMeta),
      );
    }
    if (data.containsKey('deliver_at')) {
      context.handle(
        _deliverAtMeta,
        deliverAt.isAcceptableOrUnknown(data['deliver_at']!, _deliverAtMeta),
      );
    }
    if (data.containsKey('notification_id')) {
      context.handle(
        _notificationIdMeta,
        notificationId.isAcceptableOrUnknown(
          data['notification_id']!,
          _notificationIdMeta,
        ),
      );
    }
    if (data.containsKey('delivered_at')) {
      context.handle(
        _deliveredAtMeta,
        deliveredAt.isAcceptableOrUnknown(
          data['delivered_at']!,
          _deliveredAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Message map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Message(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: $MessagesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      ),
      originalAudioPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_audio_path'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      tylerAudioPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tyler_audio_path'],
      ),
      voiceStatus: $MessagesTable.$convertervoiceStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}voice_status'],
        )!,
      ),
      voiceError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voice_error'],
      ),
      deliveryMode: $MessagesTable.$converterdeliveryMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}delivery_mode'],
        )!,
      ),
      windowDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}window_days'],
      ),
      deliverAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deliver_at'],
      ),
      notificationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notification_id'],
      ),
      deliveredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}delivered_at'],
      ),
      outcome: $MessagesTable.$converteroutcomen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}outcome'],
        ),
      ),
    );
  }

  @override
  $MessagesTable createAlias(String alias) {
    return $MessagesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MessageKind, String, String> $converterkind =
      const EnumNameConverter<MessageKind>(MessageKind.values);
  static JsonTypeConverter2<VoiceStatus, String, String> $convertervoiceStatus =
      const EnumNameConverter<VoiceStatus>(VoiceStatus.values);
  static JsonTypeConverter2<DeliveryMode, String, String>
  $converterdeliveryMode = const EnumNameConverter<DeliveryMode>(
    DeliveryMode.values,
  );
  static JsonTypeConverter2<Outcome, String, String> $converteroutcome =
      const EnumNameConverter<Outcome>(Outcome.values);
  static JsonTypeConverter2<Outcome?, String?, String?> $converteroutcomen =
      JsonTypeConverter2.asNullable($converteroutcome);
}

class Message extends DataClass implements Insertable<Message> {
  final String id;
  final MessageKind kind;
  final DateTime createdAt;
  final String? body;
  final String? originalAudioPath;
  final int? durationMs;
  final String? tylerAudioPath;
  final VoiceStatus voiceStatus;
  final String? voiceError;
  final DeliveryMode deliveryMode;
  final int? windowDays;
  final DateTime? deliverAt;
  final int? notificationId;
  final DateTime? deliveredAt;
  final Outcome? outcome;
  const Message({
    required this.id,
    required this.kind,
    required this.createdAt,
    this.body,
    this.originalAudioPath,
    this.durationMs,
    this.tylerAudioPath,
    required this.voiceStatus,
    this.voiceError,
    required this.deliveryMode,
    this.windowDays,
    this.deliverAt,
    this.notificationId,
    this.deliveredAt,
    this.outcome,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['kind'] = Variable<String>($MessagesTable.$converterkind.toSql(kind));
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || body != null) {
      map['text'] = Variable<String>(body);
    }
    if (!nullToAbsent || originalAudioPath != null) {
      map['original_audio_path'] = Variable<String>(originalAudioPath);
    }
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    if (!nullToAbsent || tylerAudioPath != null) {
      map['tyler_audio_path'] = Variable<String>(tylerAudioPath);
    }
    {
      map['voice_status'] = Variable<String>(
        $MessagesTable.$convertervoiceStatus.toSql(voiceStatus),
      );
    }
    if (!nullToAbsent || voiceError != null) {
      map['voice_error'] = Variable<String>(voiceError);
    }
    {
      map['delivery_mode'] = Variable<String>(
        $MessagesTable.$converterdeliveryMode.toSql(deliveryMode),
      );
    }
    if (!nullToAbsent || windowDays != null) {
      map['window_days'] = Variable<int>(windowDays);
    }
    if (!nullToAbsent || deliverAt != null) {
      map['deliver_at'] = Variable<DateTime>(deliverAt);
    }
    if (!nullToAbsent || notificationId != null) {
      map['notification_id'] = Variable<int>(notificationId);
    }
    if (!nullToAbsent || deliveredAt != null) {
      map['delivered_at'] = Variable<DateTime>(deliveredAt);
    }
    if (!nullToAbsent || outcome != null) {
      map['outcome'] = Variable<String>(
        $MessagesTable.$converteroutcomen.toSql(outcome),
      );
    }
    return map;
  }

  MessagesCompanion toCompanion(bool nullToAbsent) {
    return MessagesCompanion(
      id: Value(id),
      kind: Value(kind),
      createdAt: Value(createdAt),
      body: body == null && nullToAbsent ? const Value.absent() : Value(body),
      originalAudioPath: originalAudioPath == null && nullToAbsent
          ? const Value.absent()
          : Value(originalAudioPath),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      tylerAudioPath: tylerAudioPath == null && nullToAbsent
          ? const Value.absent()
          : Value(tylerAudioPath),
      voiceStatus: Value(voiceStatus),
      voiceError: voiceError == null && nullToAbsent
          ? const Value.absent()
          : Value(voiceError),
      deliveryMode: Value(deliveryMode),
      windowDays: windowDays == null && nullToAbsent
          ? const Value.absent()
          : Value(windowDays),
      deliverAt: deliverAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deliverAt),
      notificationId: notificationId == null && nullToAbsent
          ? const Value.absent()
          : Value(notificationId),
      deliveredAt: deliveredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deliveredAt),
      outcome: outcome == null && nullToAbsent
          ? const Value.absent()
          : Value(outcome),
    );
  }

  factory Message.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Message(
      id: serializer.fromJson<String>(json['id']),
      kind: $MessagesTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      body: serializer.fromJson<String?>(json['body']),
      originalAudioPath: serializer.fromJson<String?>(
        json['originalAudioPath'],
      ),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      tylerAudioPath: serializer.fromJson<String?>(json['tylerAudioPath']),
      voiceStatus: $MessagesTable.$convertervoiceStatus.fromJson(
        serializer.fromJson<String>(json['voiceStatus']),
      ),
      voiceError: serializer.fromJson<String?>(json['voiceError']),
      deliveryMode: $MessagesTable.$converterdeliveryMode.fromJson(
        serializer.fromJson<String>(json['deliveryMode']),
      ),
      windowDays: serializer.fromJson<int?>(json['windowDays']),
      deliverAt: serializer.fromJson<DateTime?>(json['deliverAt']),
      notificationId: serializer.fromJson<int?>(json['notificationId']),
      deliveredAt: serializer.fromJson<DateTime?>(json['deliveredAt']),
      outcome: $MessagesTable.$converteroutcomen.fromJson(
        serializer.fromJson<String?>(json['outcome']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(
        $MessagesTable.$converterkind.toJson(kind),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'body': serializer.toJson<String?>(body),
      'originalAudioPath': serializer.toJson<String?>(originalAudioPath),
      'durationMs': serializer.toJson<int?>(durationMs),
      'tylerAudioPath': serializer.toJson<String?>(tylerAudioPath),
      'voiceStatus': serializer.toJson<String>(
        $MessagesTable.$convertervoiceStatus.toJson(voiceStatus),
      ),
      'voiceError': serializer.toJson<String?>(voiceError),
      'deliveryMode': serializer.toJson<String>(
        $MessagesTable.$converterdeliveryMode.toJson(deliveryMode),
      ),
      'windowDays': serializer.toJson<int?>(windowDays),
      'deliverAt': serializer.toJson<DateTime?>(deliverAt),
      'notificationId': serializer.toJson<int?>(notificationId),
      'deliveredAt': serializer.toJson<DateTime?>(deliveredAt),
      'outcome': serializer.toJson<String?>(
        $MessagesTable.$converteroutcomen.toJson(outcome),
      ),
    };
  }

  Message copyWith({
    String? id,
    MessageKind? kind,
    DateTime? createdAt,
    Value<String?> body = const Value.absent(),
    Value<String?> originalAudioPath = const Value.absent(),
    Value<int?> durationMs = const Value.absent(),
    Value<String?> tylerAudioPath = const Value.absent(),
    VoiceStatus? voiceStatus,
    Value<String?> voiceError = const Value.absent(),
    DeliveryMode? deliveryMode,
    Value<int?> windowDays = const Value.absent(),
    Value<DateTime?> deliverAt = const Value.absent(),
    Value<int?> notificationId = const Value.absent(),
    Value<DateTime?> deliveredAt = const Value.absent(),
    Value<Outcome?> outcome = const Value.absent(),
  }) => Message(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    createdAt: createdAt ?? this.createdAt,
    body: body.present ? body.value : this.body,
    originalAudioPath: originalAudioPath.present
        ? originalAudioPath.value
        : this.originalAudioPath,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    tylerAudioPath: tylerAudioPath.present
        ? tylerAudioPath.value
        : this.tylerAudioPath,
    voiceStatus: voiceStatus ?? this.voiceStatus,
    voiceError: voiceError.present ? voiceError.value : this.voiceError,
    deliveryMode: deliveryMode ?? this.deliveryMode,
    windowDays: windowDays.present ? windowDays.value : this.windowDays,
    deliverAt: deliverAt.present ? deliverAt.value : this.deliverAt,
    notificationId: notificationId.present
        ? notificationId.value
        : this.notificationId,
    deliveredAt: deliveredAt.present ? deliveredAt.value : this.deliveredAt,
    outcome: outcome.present ? outcome.value : this.outcome,
  );
  Message copyWithCompanion(MessagesCompanion data) {
    return Message(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      body: data.body.present ? data.body.value : this.body,
      originalAudioPath: data.originalAudioPath.present
          ? data.originalAudioPath.value
          : this.originalAudioPath,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      tylerAudioPath: data.tylerAudioPath.present
          ? data.tylerAudioPath.value
          : this.tylerAudioPath,
      voiceStatus: data.voiceStatus.present
          ? data.voiceStatus.value
          : this.voiceStatus,
      voiceError: data.voiceError.present
          ? data.voiceError.value
          : this.voiceError,
      deliveryMode: data.deliveryMode.present
          ? data.deliveryMode.value
          : this.deliveryMode,
      windowDays: data.windowDays.present
          ? data.windowDays.value
          : this.windowDays,
      deliverAt: data.deliverAt.present ? data.deliverAt.value : this.deliverAt,
      notificationId: data.notificationId.present
          ? data.notificationId.value
          : this.notificationId,
      deliveredAt: data.deliveredAt.present
          ? data.deliveredAt.value
          : this.deliveredAt,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Message(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('createdAt: $createdAt, ')
          ..write('body: $body, ')
          ..write('originalAudioPath: $originalAudioPath, ')
          ..write('durationMs: $durationMs, ')
          ..write('tylerAudioPath: $tylerAudioPath, ')
          ..write('voiceStatus: $voiceStatus, ')
          ..write('voiceError: $voiceError, ')
          ..write('deliveryMode: $deliveryMode, ')
          ..write('windowDays: $windowDays, ')
          ..write('deliverAt: $deliverAt, ')
          ..write('notificationId: $notificationId, ')
          ..write('deliveredAt: $deliveredAt, ')
          ..write('outcome: $outcome')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    createdAt,
    body,
    originalAudioPath,
    durationMs,
    tylerAudioPath,
    voiceStatus,
    voiceError,
    deliveryMode,
    windowDays,
    deliverAt,
    notificationId,
    deliveredAt,
    outcome,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Message &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.createdAt == this.createdAt &&
          other.body == this.body &&
          other.originalAudioPath == this.originalAudioPath &&
          other.durationMs == this.durationMs &&
          other.tylerAudioPath == this.tylerAudioPath &&
          other.voiceStatus == this.voiceStatus &&
          other.voiceError == this.voiceError &&
          other.deliveryMode == this.deliveryMode &&
          other.windowDays == this.windowDays &&
          other.deliverAt == this.deliverAt &&
          other.notificationId == this.notificationId &&
          other.deliveredAt == this.deliveredAt &&
          other.outcome == this.outcome);
}

class MessagesCompanion extends UpdateCompanion<Message> {
  final Value<String> id;
  final Value<MessageKind> kind;
  final Value<DateTime> createdAt;
  final Value<String?> body;
  final Value<String?> originalAudioPath;
  final Value<int?> durationMs;
  final Value<String?> tylerAudioPath;
  final Value<VoiceStatus> voiceStatus;
  final Value<String?> voiceError;
  final Value<DeliveryMode> deliveryMode;
  final Value<int?> windowDays;
  final Value<DateTime?> deliverAt;
  final Value<int?> notificationId;
  final Value<DateTime?> deliveredAt;
  final Value<Outcome?> outcome;
  final Value<int> rowid;
  const MessagesCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.body = const Value.absent(),
    this.originalAudioPath = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.tylerAudioPath = const Value.absent(),
    this.voiceStatus = const Value.absent(),
    this.voiceError = const Value.absent(),
    this.deliveryMode = const Value.absent(),
    this.windowDays = const Value.absent(),
    this.deliverAt = const Value.absent(),
    this.notificationId = const Value.absent(),
    this.deliveredAt = const Value.absent(),
    this.outcome = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MessagesCompanion.insert({
    required String id,
    required MessageKind kind,
    required DateTime createdAt,
    this.body = const Value.absent(),
    this.originalAudioPath = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.tylerAudioPath = const Value.absent(),
    this.voiceStatus = const Value.absent(),
    this.voiceError = const Value.absent(),
    this.deliveryMode = const Value.absent(),
    this.windowDays = const Value.absent(),
    this.deliverAt = const Value.absent(),
    this.notificationId = const Value.absent(),
    this.deliveredAt = const Value.absent(),
    this.outcome = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       createdAt = Value(createdAt);
  static Insertable<Message> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<DateTime>? createdAt,
    Expression<String>? body,
    Expression<String>? originalAudioPath,
    Expression<int>? durationMs,
    Expression<String>? tylerAudioPath,
    Expression<String>? voiceStatus,
    Expression<String>? voiceError,
    Expression<String>? deliveryMode,
    Expression<int>? windowDays,
    Expression<DateTime>? deliverAt,
    Expression<int>? notificationId,
    Expression<DateTime>? deliveredAt,
    Expression<String>? outcome,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (createdAt != null) 'created_at': createdAt,
      if (body != null) 'text': body,
      if (originalAudioPath != null) 'original_audio_path': originalAudioPath,
      if (durationMs != null) 'duration_ms': durationMs,
      if (tylerAudioPath != null) 'tyler_audio_path': tylerAudioPath,
      if (voiceStatus != null) 'voice_status': voiceStatus,
      if (voiceError != null) 'voice_error': voiceError,
      if (deliveryMode != null) 'delivery_mode': deliveryMode,
      if (windowDays != null) 'window_days': windowDays,
      if (deliverAt != null) 'deliver_at': deliverAt,
      if (notificationId != null) 'notification_id': notificationId,
      if (deliveredAt != null) 'delivered_at': deliveredAt,
      if (outcome != null) 'outcome': outcome,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MessagesCompanion copyWith({
    Value<String>? id,
    Value<MessageKind>? kind,
    Value<DateTime>? createdAt,
    Value<String?>? body,
    Value<String?>? originalAudioPath,
    Value<int?>? durationMs,
    Value<String?>? tylerAudioPath,
    Value<VoiceStatus>? voiceStatus,
    Value<String?>? voiceError,
    Value<DeliveryMode>? deliveryMode,
    Value<int?>? windowDays,
    Value<DateTime?>? deliverAt,
    Value<int?>? notificationId,
    Value<DateTime?>? deliveredAt,
    Value<Outcome?>? outcome,
    Value<int>? rowid,
  }) {
    return MessagesCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      createdAt: createdAt ?? this.createdAt,
      body: body ?? this.body,
      originalAudioPath: originalAudioPath ?? this.originalAudioPath,
      durationMs: durationMs ?? this.durationMs,
      tylerAudioPath: tylerAudioPath ?? this.tylerAudioPath,
      voiceStatus: voiceStatus ?? this.voiceStatus,
      voiceError: voiceError ?? this.voiceError,
      deliveryMode: deliveryMode ?? this.deliveryMode,
      windowDays: windowDays ?? this.windowDays,
      deliverAt: deliverAt ?? this.deliverAt,
      notificationId: notificationId ?? this.notificationId,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      outcome: outcome ?? this.outcome,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $MessagesTable.$converterkind.toSql(kind.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (body.present) {
      map['text'] = Variable<String>(body.value);
    }
    if (originalAudioPath.present) {
      map['original_audio_path'] = Variable<String>(originalAudioPath.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (tylerAudioPath.present) {
      map['tyler_audio_path'] = Variable<String>(tylerAudioPath.value);
    }
    if (voiceStatus.present) {
      map['voice_status'] = Variable<String>(
        $MessagesTable.$convertervoiceStatus.toSql(voiceStatus.value),
      );
    }
    if (voiceError.present) {
      map['voice_error'] = Variable<String>(voiceError.value);
    }
    if (deliveryMode.present) {
      map['delivery_mode'] = Variable<String>(
        $MessagesTable.$converterdeliveryMode.toSql(deliveryMode.value),
      );
    }
    if (windowDays.present) {
      map['window_days'] = Variable<int>(windowDays.value);
    }
    if (deliverAt.present) {
      map['deliver_at'] = Variable<DateTime>(deliverAt.value);
    }
    if (notificationId.present) {
      map['notification_id'] = Variable<int>(notificationId.value);
    }
    if (deliveredAt.present) {
      map['delivered_at'] = Variable<DateTime>(deliveredAt.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(
        $MessagesTable.$converteroutcomen.toSql(outcome.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MessagesCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('createdAt: $createdAt, ')
          ..write('body: $body, ')
          ..write('originalAudioPath: $originalAudioPath, ')
          ..write('durationMs: $durationMs, ')
          ..write('tylerAudioPath: $tylerAudioPath, ')
          ..write('voiceStatus: $voiceStatus, ')
          ..write('voiceError: $voiceError, ')
          ..write('deliveryMode: $deliveryMode, ')
          ..write('windowDays: $windowDays, ')
          ..write('deliverAt: $deliverAt, ')
          ..write('notificationId: $notificationId, ')
          ..write('deliveredAt: $deliveredAt, ')
          ..write('outcome: $outcome, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $MessagesTable messages = $MessagesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [messages];
}

typedef $$MessagesTableCreateCompanionBuilder = MessagesCompanion Function({
  required String id,
  required MessageKind kind,
  required DateTime createdAt,
  Value<String?> body,
  Value<String?> originalAudioPath,
  Value<int?> durationMs,
  Value<String?> tylerAudioPath,
  Value<VoiceStatus> voiceStatus,
  Value<String?> voiceError,
  Value<DeliveryMode> deliveryMode,
  Value<int?> windowDays,
  Value<DateTime?> deliverAt,
  Value<int?> notificationId,
  Value<DateTime?> deliveredAt,
  Value<Outcome?> outcome,
  Value<int> rowid,
});
typedef $$MessagesTableUpdateCompanionBuilder = MessagesCompanion Function({
  Value<String> id,
  Value<MessageKind> kind,
  Value<DateTime> createdAt,
  Value<String?> body,
  Value<String?> originalAudioPath,
  Value<int?> durationMs,
  Value<String?> tylerAudioPath,
  Value<VoiceStatus> voiceStatus,
  Value<String?> voiceError,
  Value<DeliveryMode> deliveryMode,
  Value<int?> windowDays,
  Value<DateTime?> deliverAt,
  Value<int?> notificationId,
  Value<DateTime?> deliveredAt,
  Value<Outcome?> outcome,
  Value<int> rowid,
});

class $$MessagesTableFilterComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MessageKind, MessageKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalAudioPath => $composableBuilder(
    column: $table.originalAudioPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tylerAudioPath => $composableBuilder(
    column: $table.tylerAudioPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<VoiceStatus, VoiceStatus, String>
  get voiceStatus => $composableBuilder(
    column: $table.voiceStatus,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get voiceError => $composableBuilder(
    column: $table.voiceError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DeliveryMode, DeliveryMode, String>
  get deliveryMode => $composableBuilder(
    column: $table.deliveryMode,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get windowDays => $composableBuilder(
    column: $table.windowDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deliverAt => $composableBuilder(
    column: $table.deliverAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deliveredAt => $composableBuilder(
    column: $table.deliveredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Outcome?, Outcome, String> get outcome =>
      $composableBuilder(
        column: $table.outcome,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$MessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalAudioPath => $composableBuilder(
    column: $table.originalAudioPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tylerAudioPath => $composableBuilder(
    column: $table.tylerAudioPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voiceStatus => $composableBuilder(
    column: $table.voiceStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voiceError => $composableBuilder(
    column: $table.voiceError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deliveryMode => $composableBuilder(
    column: $table.deliveryMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get windowDays => $composableBuilder(
    column: $table.windowDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deliverAt => $composableBuilder(
    column: $table.deliverAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deliveredAt => $composableBuilder(
    column: $table.deliveredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MessageKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get originalAudioPath => $composableBuilder(
    column: $table.originalAudioPath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tylerAudioPath => $composableBuilder(
    column: $table.tylerAudioPath,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<VoiceStatus, String> get voiceStatus =>
      $composableBuilder(
        column: $table.voiceStatus,
        builder: (column) => column,
      );

  GeneratedColumn<String> get voiceError => $composableBuilder(
    column: $table.voiceError,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DeliveryMode, String> get deliveryMode =>
      $composableBuilder(
        column: $table.deliveryMode,
        builder: (column) => column,
      );

  GeneratedColumn<int> get windowDays => $composableBuilder(
    column: $table.windowDays,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deliverAt =>
      $composableBuilder(column: $table.deliverAt, builder: (column) => column);

  GeneratedColumn<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deliveredAt => $composableBuilder(
    column: $table.deliveredAt,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Outcome?, String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);
}

class $$MessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MessagesTable,
          Message,
          $$MessagesTableFilterComposer,
          $$MessagesTableOrderingComposer,
          $$MessagesTableAnnotationComposer,
          $$MessagesTableCreateCompanionBuilder,
          $$MessagesTableUpdateCompanionBuilder,
          (Message, BaseReferences<_$AppDatabase, $MessagesTable, Message>),
          Message,
          PrefetchHooks Function()
        > {
  $$MessagesTableTableManager(_$AppDatabase db, $MessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<MessageKind> kind = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> body = const Value.absent(),
                Value<String?> originalAudioPath = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<String?> tylerAudioPath = const Value.absent(),
                Value<VoiceStatus> voiceStatus = const Value.absent(),
                Value<String?> voiceError = const Value.absent(),
                Value<DeliveryMode> deliveryMode = const Value.absent(),
                Value<int?> windowDays = const Value.absent(),
                Value<DateTime?> deliverAt = const Value.absent(),
                Value<int?> notificationId = const Value.absent(),
                Value<DateTime?> deliveredAt = const Value.absent(),
                Value<Outcome?> outcome = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessagesCompanion(
                id: id,
                kind: kind,
                createdAt: createdAt,
                body: body,
                originalAudioPath: originalAudioPath,
                durationMs: durationMs,
                tylerAudioPath: tylerAudioPath,
                voiceStatus: voiceStatus,
                voiceError: voiceError,
                deliveryMode: deliveryMode,
                windowDays: windowDays,
                deliverAt: deliverAt,
                notificationId: notificationId,
                deliveredAt: deliveredAt,
                outcome: outcome,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required MessageKind kind,
                required DateTime createdAt,
                Value<String?> body = const Value.absent(),
                Value<String?> originalAudioPath = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<String?> tylerAudioPath = const Value.absent(),
                Value<VoiceStatus> voiceStatus = const Value.absent(),
                Value<String?> voiceError = const Value.absent(),
                Value<DeliveryMode> deliveryMode = const Value.absent(),
                Value<int?> windowDays = const Value.absent(),
                Value<DateTime?> deliverAt = const Value.absent(),
                Value<int?> notificationId = const Value.absent(),
                Value<DateTime?> deliveredAt = const Value.absent(),
                Value<Outcome?> outcome = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessagesCompanion.insert(
                id: id,
                kind: kind,
                createdAt: createdAt,
                body: body,
                originalAudioPath: originalAudioPath,
                durationMs: durationMs,
                tylerAudioPath: tylerAudioPath,
                voiceStatus: voiceStatus,
                voiceError: voiceError,
                deliveryMode: deliveryMode,
                windowDays: windowDays,
                deliverAt: deliverAt,
                notificationId: notificationId,
                deliveredAt: deliveredAt,
                outcome: outcome,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MessagesTable, Message>(table),
                  BaseReferences<_$AppDatabase, $MessagesTable, Message>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MessagesTable,
      Message,
      $$MessagesTableFilterComposer,
      $$MessagesTableOrderingComposer,
      $$MessagesTableAnnotationComposer,
      $$MessagesTableCreateCompanionBuilder,
      $$MessagesTableUpdateCompanionBuilder,
      (Message, BaseReferences<_$AppDatabase, $MessagesTable, Message>),
      Message,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MessagesTableTableManager get messages =>
      $$MessagesTableTableManager(_db, _db.messages);
}
