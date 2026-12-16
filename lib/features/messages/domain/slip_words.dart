import 'dart:ui';

import '../../../core/theme/inks.dart';
import '../../../core/util/format.dart';
import '../data/database.dart';

/// He is holding it: set to come back, and not back yet.
bool isHolding(Message m) =>
    m.deliveryMode != DeliveryMode.keep && m.deliveredAt == null;

/// His display's line, two rows, or null when there is nothing true to say.
String? tapeLine(List<Message> messages) {
  final n = messages.where(isHolding).length;
  if (n == 0) return null;
  return "I'M KEEPING\n$n OF THESE.";
}

/// Tile colour by where it stands with him, so the stack reads at a
/// glance: lilac while he holds it, red when it has come back and waits for
/// you, bone once it is settled. The state is always printed in words too.
Color slipTone(Message m, DateTime now) {
  if (isHolding(m)) return Inks.held;
  if (m.deliveredAt != null && m.outcome == null) return Inks.signal;
  return Inks.bone;
}

/// Age printed as words, so it never relies on tone alone.
String ageWords(Message m, DateTime now) {
  final days = now.difference(m.createdAt).inDays;
  if (days < 1) return 'today';
  // Non-breaking spaces: "19 days old" never wraps into "19 days / old".
  if (days == 1) return '1\u00A0day\u00A0old';
  return '$days\u00A0days\u00A0old';
}

/// "Voice · 0:42" or "Written".
String kindWords(Message m) {
  final ms = m.durationMs;
  if (m.kind == MessageKind.voice) {
    return ms == null ? 'Voice' : 'Voice · ${Fmt.duration(ms)}';
  }
  return 'Written';
}

/// The first line of your words, if there are any.
String? firstLine(Message m) {
  final text = m.body?.trim();
  if (text == null || text.isEmpty) return null;
  return text.split('\n').first.trim();
}

/// Where it stands with him, in words.
String deliveryWords(Message m, DateTime now) {
  final delivered = m.deliveredAt;
  if (m.outcome == Outcome.letGo) return 'You let it go';
  if (m.outcome == Outcome.stillTrue) return 'Still true';
  if (delivered != null) return 'Came back ${Fmt.dayMonth(delivered)}';
  return switch (m.deliveryMode) {
    DeliveryMode.keep => 'Kept',
    DeliveryMode.random => "He'll bring it back",
    DeliveryMode.exact => 'Back ${Fmt.backAt(m.deliverAt!, now)}',
  };
}

/// Shown when exact alarms are refused and he is still holding it.
const lateWords = 'He may be a few minutes late';

/// Where his voice stands, in words. Null when there is nothing to say.
String? voiceWords(Message m) {
  return switch (m.voiceStatus) {
    VoiceStatus.none => null,
    VoiceStatus.pending => 'Making his voice',
    VoiceStatus.ready => 'His voice ready',
    VoiceStatus.offline => "No signal. He'll use your voice, made rough.",
    VoiceStatus.failed => m.voiceError ?? 'His voice failed.',
  };
}
