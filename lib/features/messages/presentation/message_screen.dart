import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/audio/player.dart';
import '../../../core/providers.dart';
import '../../../core/router/messenger.dart';
import '../../../core/theme/theme.dart';
import '../../../core/util/format.dart';
import '../../../core/widgets/burn.dart';
import '../../../core/widgets/paper_text_button.dart';
import '../../../core/widgets/play_button.dart';
import '../data/database.dart';
import '../domain/message_actions.dart';
import '../domain/slip_words.dart';
import 'message_menu.dart';
import 'message_providers.dart';
import 'when_step.dart';

/// What did I say? Your view of one message.
class MessageScreen extends ConsumerWidget {
  const MessageScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final message = ref.watch(messageProvider(id));
    final m = message.value;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (m != null)
            PopupMenuButton<MessageMenuAction>(
              tooltip: 'More',
              icon: const Icon(Icons.more_vert),
              itemBuilder: (_) => messageMenuItems,
              onSelected: (choice) async {
                if (choice == MessageMenuAction.reschedule) {
                  await runMessageMenuAction(context, ref, id, choice);
                  return;
                }
                // Delete leaves the detail route; Undo shows on Home.
                final actions = ref.read(messageActionsProvider);
                final messenger = ref.read(messengerKeyProvider).currentState;
                context.pop();
                await deleteWithUndo(actions, messenger, id);
              },
            ),
        ],
      ),
      body: switch (message) {
        AsyncData(value: final m?) => _Body(message: m),
        AsyncData() => const _Gone(),
        AsyncError() => const _Gone(),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

class _Gone extends StatelessWidget {
  const _Gone();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(Space.margin),
      child: Text(
        "It's gone. You threw it away.",
        style: TylerType.body.copyWith(color: Inks.stock),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.message});

  final Message message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    final late = !(ref.watch(exactAlarmsProvider).value ?? true);
    final m = message;
    final text = m.body?.trim();
    final lines = text == null || text.isEmpty ? <String>[] : text.split('\n');
    final voice = voiceWords(m);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        Space.margin,
        Space.s8,
        Space.margin,
        Space.s48,
      ),
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: slipTone(m, now),
            borderRadius: const BorderRadius.all(Radius.circular(Radii.slip)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(Space.margin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${kindWords(m)} · ${Fmt.dayMonth(m.createdAt)} '
                  '${Fmt.clock(m.createdAt)}\u00A0· ${ageWords(m, now)}',
                  style: TylerType.note,
                ),
                const SizedBox(height: Space.s4),
                Text(
                  deliveryWords(m, now),
                  style: TylerType.note.copyWith(fontWeight: FontWeight.w700),
                ),
                if (late && isHolding(m))
                  const Text(lateWords, style: TylerType.note),
                if (lines.isNotEmpty) ...[
                  const SizedBox(height: Space.s16),
                  Text(lines.first, style: TylerType.title),
                  if (lines.length > 1) ...[
                    const SizedBox(height: Space.s8),
                    Text(
                      lines.skip(1).join('\n').trim(),
                      style: TylerType.body,
                    ),
                  ],
                ],
                if (voice != null) ...[
                  const SizedBox(height: Space.s16),
                  Row(
                    children: [
                      if (m.voiceStatus == VoiceStatus.pending) ...[
                        const FillingBurn(size: Sizes.slipStatusMark),
                        const SizedBox(width: Space.s8),
                      ],
                      Expanded(child: Text(voice, style: TylerType.note)),
                      if (m.voiceStatus == VoiceStatus.failed)
                        PaperTextButton(
                          label: 'Try again',
                          style: TylerType.note,
                          onPressed: () =>
                              ref.read(messageActionsProvider).retryVoice(m.id),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        if (m.originalAudioPath != null || m.tylerAudioPath != null) ...[
          const SizedBox(height: Space.s24),
          _VoicePlayer(message: m),
        ],
      ],
    );
  }
}

enum _Voice { yours, his }

/// Plays your recording, or his version, with a switch when both exist.
class _VoicePlayer extends ConsumerStatefulWidget {
  const _VoicePlayer({required this.message});

  final Message message;

  @override
  ConsumerState<_VoicePlayer> createState() => _VoicePlayerState();
}

class _VoicePlayerState extends ConsumerState<_VoicePlayer> {
  late final Player _player;
  StreamSubscription<PlayerState>? _sub;
  _Voice _voice = _Voice.yours;
  String? _loaded;
  String? _error;

  @override
  void initState() {
    super.initState();
    _player = ref.read(playerFactoryProvider)();
    _sub = _player.states.listen((_) {
      if (mounted) setState(() {});
    });
    _voice = widget.message.originalAudioPath == null
        ? _Voice.his
        : _Voice.yours;
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    unawaited(_player.dispose());
    super.dispose();
  }

  String? get _path => _voice == _Voice.his
      ? widget.message.tylerAudioPath
      : widget.message.originalAudioPath;

  Future<void> _toggle() async {
    if (_player.state.playing) return _player.pause();
    final path = _path;
    if (path == null) return;
    try {
      if (_loaded != path) {
        await _player.load(path);
        _loaded = path;
      }
      await _player.play();
      if (mounted) setState(() => _error = null);
    } on Object {
      unawaited(ref.read(hapticsProvider).reject());
      if (mounted) setState(() => _error = "This recording won't play.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.message;
    final both = m.originalAudioPath != null && m.tylerAudioPath != null;
    final s = _player.state;
    final note = TylerType.note.copyWith(color: Inks.stock);
    final total = s.duration?.inMilliseconds ?? m.durationMs ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (both) ...[
          SegmentedButton<_Voice>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: _Voice.yours, label: Text('Your voice')),
              ButtonSegment(value: _Voice.his, label: Text('His voice')),
            ],
            selected: {_voice},
            onSelectionChanged: (v) async {
              await _player.pause();
              setState(() => _voice = v.first);
            },
          ),
          const SizedBox(height: Space.s16),
        ],
        Row(
          children: [
            PlayButton(playing: s.playing, onTap: _toggle),
            const SizedBox(width: Space.s16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Progress(value: s.progress),
                  const SizedBox(height: Space.s8),
                  Text(
                    '${Fmt.duration(s.position.inMilliseconds)} / '
                    '${Fmt.duration(total)}',
                    style: note,
                  ),
                ],
              ),
            ),
          ],
        ),
        if (_error != null) ...[
          const SizedBox(height: Space.s8),
          Text(_error!, style: note),
        ],
      ],
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Space.s4,
      child: Stack(
        children: [
          const Align(
            child: SizedBox(
              height: Sizes.hairline,
              width: double.infinity,
              child: ColoredBox(color: Inks.stock),
            ),
          ),
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: value,
            child: const ColoredBox(color: Inks.stock),
          ),
        ],
      ),
    );
  }
}

/// "Pick a new time": the same inline step as at the end of create.
class RescheduleScreen extends ConsumerWidget {
  const RescheduleScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(Space.margin),
        children: [
          WhenStep(
            onChosen: (when) async {
              await ref.read(messageActionsProvider).reschedule(id, when);
              if (context.mounted) context.pop();
            },
          ),
        ],
      ),
    );
  }
}
