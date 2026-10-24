import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/haptics/haptics.dart';
import '../../../core/providers.dart';
import '../../../core/util/ids.dart';
import '../../delivery/data/notification_service.dart';
import '../../delivery/domain/scheduler.dart';
import '../../settings/data/settings_repository.dart';
import '../../voice/domain/voice_pipeline.dart';
import '../data/message_repository.dart';
import '../presentation/message_providers.dart';

/// When he brings it back.
sealed class When {
  const When();
}

/// "Just keep it": never delivered.
class KeepIt extends When {
  const KeepIt();
}

/// "Pick a time".
class AtTime extends When {
  const AtTime(this.at);
  final DateTime at;
}

/// "Let him decide" inside a window.
class LetHimDecide extends When {
  const LetHimDecide(this.windowDays);
  final int windowDays;
}

/// What you made on the record or write route, before it is kept.
class Draft {
  const Draft.voice({
    required this.id,
    required String this.audioPath,
    required int this.durationMs,
  }) : kind = MessageKind.voice,
       text = null;

  const Draft.text({required this.id, required String this.text})
    : kind = MessageKind.text,
      audioPath = null,
      durationMs = null;

  final String id;
  final MessageKind kind;
  final String? text;
  final String? audioPath;
  final int? durationMs;
}

String newMessageId() => const Uuid().v4();

/// Every change to a message goes through here, so the database, the
/// notification and his voice never disagree.
class MessageActions {
  MessageActions({
    required this._messages,
    required this._notifications,
    required this._voice,
    required this._settings,
    required this._haptics,
    required this._clock,
    required this._random,
    required this._onLanded,
    required this._onPermissionsChanged,
  });

  final MessageRepository _messages;
  final NotificationService _notifications;
  final VoicePipeline _voice;
  final SettingsRepository _settings;
  final Haptics _haptics;
  final DateTime Function() _clock;
  final Random _random;
  final void Function(String id) _onLanded;
  final void Function() _onPermissionsChanged;

  /// Saves a draft with its "when", schedules him, then starts his voice.
  Future<Message> keep(Draft draft, When when) async {
    final now = _clock();
    final base = Message(
      id: draft.id,
      kind: draft.kind,
      createdAt: now,
      body: draft.text,
      originalAudioPath: draft.audioPath,
      durationMs: draft.durationMs,
      voiceStatus: VoiceStatus.pending,
      deliveryMode: DeliveryMode.keep,
      notificationId: notificationIdFor(draft.id),
    );
    final message = _withWhen(base, when, now);
    await _messages.put(message);
    await _schedule(message);
    unawaited(_haptics.confirm());
    _onLanded(message.id);
    unawaited(_voice.run(message.id));
    return message;
  }

  /// Picks a new "when" for an existing message.
  Future<void> reschedule(String id, When when) async {
    final current = await _messages.get(id);
    if (current == null) return;
    await _cancel(current);
    final next = _withWhen(
      current.copyWith(
        deliveredAt: const Value(null),
        outcome: const Value(null),
      ),
      when,
      _clock(),
    );
    await _messages.put(next);
    await _schedule(next);
    unawaited(_haptics.confirm());
  }

  /// Deletes now; returns the row so Undo can put it back.
  Future<Message?> delete(String id) async {
    final current = await _messages.get(id);
    if (current == null) return null;
    await _cancel(current);
    await _messages.delete(id);
    unawaited(_haptics.reject());
    return current;
  }

  /// Undo: the row comes back with its schedule.
  Future<void> undoDelete(Message message) async {
    await _messages.put(message);
    final at = message.deliverAt;
    if (message.deliveredAt == null && at != null && at.isAfter(_clock())) {
      await _schedule(message);
    }
  }

  /// After the Undo window: the files go too.
  Future<void> purgeFiles(Message message) async {
    for (final path in [message.originalAudioPath, message.tylerAudioPath]) {
      if (path == null) continue;
      final file = File(path);
      if (file.existsSync()) await file.delete();
    }
  }

  /// Arrival opened: he is back.
  Future<void> markArrived(String id) async {
    final current = await _messages.get(id);
    if (current == null || current.deliveredAt != null) return;
    await _cancel(current);
    await _messages.update(id, MessagesCompanion(deliveredAt: Value(_clock())));
  }

  Future<void> setOutcome(String id, Outcome outcome) {
    return _messages.update(id, MessagesCompanion(outcome: Value(outcome)));
  }

  /// On start and resume: anything whose time has passed has come back, and
  /// everything he still holds is registered again (idempotent).
  Future<void> reconcile() async {
    final now = _clock();
    for (final message in await _messages.holding()) {
      final at = message.deliverAt;
      if (at == null) continue;
      if (!at.isAfter(now)) {
        await _messages.update(
          message.id,
          MessagesCompanion(deliveredAt: Value(at)),
        );
      } else {
        await _notifications.schedule(message);
      }
    }
  }

  Future<void> retryVoice(String id) async {
    unawaited(_haptics.confirm());
    await _voice.run(id);
  }

  /// Settings test: a real arrival in two minutes. Returns when.
  Future<DateTime> testArrival() async {
    final at = _clock().add(const Duration(minutes: 2));
    await keep(
      Draft.text(
        id: newMessageId(),
        text: 'A test from Settings. If this came back, he works.',
      ),
      AtTime(at),
    );
    return at;
  }

  Message _withWhen(Message m, When when, DateTime now) {
    return switch (when) {
      KeepIt() => m.copyWith(
        deliveryMode: DeliveryMode.keep,
        windowDays: const Value(null),
        deliverAt: const Value(null),
      ),
      AtTime(:final at) => m.copyWith(
        deliveryMode: DeliveryMode.exact,
        windowDays: const Value(null),
        deliverAt: Value(at),
      ),
      LetHimDecide(:final windowDays) => m.copyWith(
        deliveryMode: DeliveryMode.random,
        windowDays: Value(windowDays),
        deliverAt: Value(
          pickDeliverAt(now: now, windowDays: windowDays, random: _random),
        ),
      ),
    };
  }

  Future<void> _schedule(Message m) async {
    if (m.deliveryMode == DeliveryMode.keep || m.deliverAt == null) return;
    await _notifications.requestNotifications();
    if (!await _notifications.canScheduleExact() &&
        !await _settings.askedExactAlarms()) {
      await _settings.setAskedExactAlarms();
      await _notifications.requestExact();
    }
    _onPermissionsChanged();
    await _notifications.schedule(m);
  }

  Future<void> _cancel(Message m) async {
    final id = m.notificationId;
    if (id != null) await _notifications.cancel(id);
  }
}

final messageActionsProvider = Provider<MessageActions>((ref) {
  return MessageActions(
    messages: ref.watch(messageRepositoryProvider),
    notifications: ref.watch(notificationServiceProvider),
    voice: ref.watch(voicePipelineProvider),
    settings: ref.watch(settingsRepositoryProvider),
    haptics: ref.watch(hapticsProvider),
    clock: ref.watch(clockProvider),
    random: ref.watch(randomProvider),
    onLanded: (id) => ref.read(landingProvider.notifier).land(id),
    onPermissionsChanged: () => ref.invalidate(exactAlarmsProvider),
  );
});
