import 'package:tyler/features/messages/data/database.dart';

import 'harness.dart';

/// A lived-in stack: every age tone and every state in words.
final slips = <Message>[
  msg(
    'fresh',
    age: const Duration(minutes: 3),
    durationMs: 31000,
    voice: VoiceStatus.pending,
    mode: DeliveryMode.random,
    deliverAt: fixedNow.add(const Duration(days: 4)),
  ),
  msg(
    'monday',
    kind: MessageKind.text,
    age: const Duration(days: 2, hours: 3),
    body: 'Call your brother before the weekend. Not a text. Call.',
    voice: VoiceStatus.ready,
    mode: DeliveryMode.exact,
    deliverAt: DateTime(2026, 10, 26, 21, 40),
    withTyler: true,
  ),
  msg(
    'nosignal',
    age: const Duration(days: 5),
    body: "You said you'd stop checking work email after nine.",
    voice: VoiceStatus.offline,
    mode: DeliveryMode.random,
    deliverAt: fixedNow.add(const Duration(days: 2)),
  ),
  msg(
    'came',
    age: const Duration(days: 11),
    durationMs: 58000,
    body: "I'm going to ask for the raise in November.",
    voice: VoiceStatus.ready,
    mode: DeliveryMode.random,
    deliverAt: DateTime(2026, 10, 20, 19, 12),
    deliveredAt: DateTime(2026, 10, 20, 19, 12),
    withTyler: true,
  ),
  msg(
    'failed',
    kind: MessageKind.text,
    age: const Duration(days: 19),
    body: 'Run the half marathon. Sign up tonight.',
    voice: VoiceStatus.failed,
    voiceError: "Out of free credits this month. He'll use your voice.",
  ),
  msg(
    'old',
    age: const Duration(days: 64),
    durationMs: 104000,
    body: 'Nobody is coming to make it better. Do it yourself.',
    voice: VoiceStatus.ready,
    mode: DeliveryMode.exact,
    deliverAt: DateTime(2026, 9, 1, 8, 30),
    deliveredAt: DateTime(2026, 9, 1, 8, 30),
    outcome: Outcome.stillTrue,
    withTyler: true,
  ),
];

/// Text he has no voice for.
final textOnly = msg(
  'textonly',
  kind: MessageKind.text,
  age: const Duration(days: 9, hours: 2),
  body: 'You are not your job. Leave at six on Friday and go see the sea.',
  voice: VoiceStatus.offline,
  mode: DeliveryMode.random,
  deliverAt: fixedNow,
);
