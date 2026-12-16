import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/audio/player.dart';
import '../../../core/providers.dart';
import '../../../core/theme/theme.dart';
import '../../../core/util/format.dart';
import '../../../core/widgets/play_button.dart';
import '../../messages/domain/message_actions.dart';
import '../../messages/presentation/when_step.dart';
import '../data/recorder.dart';
import 'waveform.dart';

/// Voice messages stop here (keeps free credits usable).
const maxRecording = Duration(minutes: 2);

/// The stages of the record route.
enum RecordStage { ready, recording, review, when, leaving, micOff }

/// Am I recording, and is it working?
class RecordScreen extends ConsumerStatefulWidget {
  const RecordScreen({super.key, this.initialStage});

  /// Lets goldens open on a given stage.
  @visibleForTesting
  final RecordStage? initialStage;

  @override
  ConsumerState<RecordScreen> createState() => RecordScreenState();
}

@visibleForTesting
class RecordScreenState extends ConsumerState<RecordScreen> {
  late final Recorder _recorder;
  late final Player _player;
  late RecordStage _stage = widget.initialStage ?? RecordStage.ready;
  final _levels = <double>[];
  final _watch = Stopwatch();
  StreamSubscription<double>? _levelSub;
  StreamSubscription<PlayerState>? _playerSub;
  Timer? _tick;
  String? _id;
  String? _path;
  Duration _elapsed = Duration.zero;
  bool _micBlocked = false;
  String? _note;
  bool _leaveNow = false;

  @override
  void initState() {
    super.initState();
    _recorder = ref.read(recorderFactoryProvider)();
    _player = ref.read(playerFactoryProvider)();
    _playerSub = _player.states.listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    unawaited(_levelSub?.cancel());
    unawaited(_playerSub?.cancel());
    unawaited(_recorder.dispose());
    unawaited(_player.dispose());
    super.dispose();
  }

  /// Seeds a stage for goldens.
  @visibleForTesting
  void debugShow({
    required Duration elapsed,
    List<double> levels = const [],
    String? note,
    bool micBlocked = false,
  }) {
    setState(() {
      _elapsed = elapsed;
      _levels
        ..clear()
        ..addAll(levels);
      _note = note;
      _micBlocked = micBlocked;
      _path = 'debug.m4a';
      _id = 'debug';
    });
  }

  Future<void> _start() async {
    final haptics = ref.read(hapticsProvider);
    final access = await _recorder.micAccess();
    if (!mounted) return;
    if (access != MicAccess.granted) {
      unawaited(haptics.reject());
      setState(() {
        _stage = RecordStage.micOff;
        _micBlocked = access == MicAccess.blocked;
      });
      return;
    }
    final dir = await ref.read(audioDirProvider)();
    final id = _id ?? newMessageId();
    final path = '${dir.path}${Platform.pathSeparator}$id.m4a';
    try {
      await _recorder.start(path);
    } on Object {
      unawaited(haptics.reject());
      if (mounted) {
        setState(() => _note = "The microphone wouldn't start. Try again.");
      }
      return;
    }
    if (!mounted) return;
    unawaited(haptics.confirm());
    _levels.clear();
    _watch
      ..reset()
      ..start();
    _levelSub = _recorder.levels().listen((level) {
      if (!mounted) return;
      setState(() {
        _levels.add(level);
        if (_levels.length > 200) _levels.removeAt(0);
      });
    }, onError: (Object _) => _stop(failed: true));
    _tick = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted) return;
      setState(() => _elapsed = _watch.elapsed);
      if (_watch.elapsed >= maxRecording) _stop();
    });
    setState(() {
      _id = id;
      _path = path;
      _note = null;
      _stage = RecordStage.recording;
    });
  }

  Future<void> _stop({bool failed = false}) async {
    if (_stage != RecordStage.recording) return;
    _tick?.cancel();
    _watch.stop();
    unawaited(_levelSub?.cancel());
    _levelSub = null;
    final haptics = ref.read(hapticsProvider);
    String? path;
    try {
      path = await _recorder.stop();
    } on Object {
      failed = true;
      path = _path;
    }
    if (!mounted) return;
    final kept = path != null && File(path).existsSync();
    if (failed) unawaited(haptics.reject());
    if (!kept) {
      setState(() {
        _stage = RecordStage.ready;
        _note = 'Recording failed. Nothing was caught.';
      });
      return;
    }
    unawaited(haptics.confirm());
    _elapsed = _watch.elapsed;
    try {
      await _player.load(path);
    } on Object {
      // Review still offers keep and re-record without playback.
    }
    if (!mounted) return;
    setState(() {
      _path = path;
      _stage = RecordStage.review;
      _note = failed
          ? 'Recording stopped at ${Fmt.duration(_elapsed.inMilliseconds)}. '
                'What was caught is kept.'
          : null;
    });
  }

  Future<void> _reRecord() async {
    await _player.pause();
    final path = _path;
    if (path != null) {
      final f = File(path);
      if (f.existsSync()) f.deleteSync();
    }
    if (!mounted) return;
    setState(() {
      _stage = RecordStage.ready;
      _elapsed = Duration.zero;
      _levels.clear();
      _note = null;
    });
  }

  Future<void> _keep(When when) async {
    await _player.pause();
    await ref
        .read(messageActionsProvider)
        .keep(
          Draft.voice(
            id: _id!,
            audioPath: _path!,
            durationMs: _elapsed.inMilliseconds,
          ),
          when,
        );
    _leave();
  }

  Future<void> _throwAway() async {
    await _player.pause();
    final path = _path;
    if (path != null) {
      final f = File(path);
      if (f.existsSync()) f.deleteSync();
    }
    _leave();
  }

  void _leave() {
    if (!mounted) return;
    setState(() => _leaveNow = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.pop();
    });
  }

  Future<void> _onBack() async {
    switch (_stage) {
      case RecordStage.recording:
        await _stop();
        if (mounted && _stage == RecordStage.review) {
          setState(() => _stage = RecordStage.leaving);
        }
      case RecordStage.review || RecordStage.when:
        await _player.pause();
        setState(() => _stage = RecordStage.leaving);
      case RecordStage.leaving:
        setState(() => _stage = RecordStage.review);
      case RecordStage.ready || RecordStage.micOff:
        break;
    }
  }

  bool get _canPop =>
      _leaveNow || _stage == RecordStage.ready || _stage == RecordStage.micOff;

  @override
  Widget build(BuildContext context) {
    final note = TylerType.note.copyWith(color: Inks.ink);
    final status = switch (_stage) {
      RecordStage.ready => 'Ready',
      RecordStage.recording => 'Recording',
      RecordStage.review => 'Listen back',
      RecordStage.when => 'Kept for now',
      RecordStage.leaving => 'Paused',
      RecordStage.micOff => 'Microphone off',
    };
    return PopScope(
      canPop: _canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_onBack());
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.margin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: Space.s72),
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: chromeMaxTextScale,
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Back',
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                        const SizedBox(width: Space.s8),
                        Expanded(child: Text(status, style: note)),
                        Text(
                          'Max ${Fmt.duration(maxRecording.inMilliseconds)}',
                          style: note.copyWith(color: Inks.grey),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(child: _middle(note)),
                // Loose, so the "when" step scrolls instead of overflowing
                // at large font scales.
                if (_stage == RecordStage.when || _stage == RecordStage.leaving)
                  Flexible(
                    flex: 3,
                    child: SingleChildScrollView(child: _bottom(note)),
                  )
                else
                  _bottom(note),
                const SizedBox(height: Space.s24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _middle(TextStyle note) {
    final body = TylerType.body.copyWith(color: Inks.ink);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_stage != RecordStage.when &&
            _stage != RecordStage.micOff &&
            _stage != RecordStage.leaving) ...[
          _Counter(
            elapsed: _elapsed,
            live: _stage == RecordStage.recording,
          ),
          const SizedBox(height: Space.s24),
        ],
        if (_stage != RecordStage.when) Waveform(levels: _levels),
        const SizedBox(height: Space.s24),
        if (_stage == RecordStage.ready && _note == null)
          Text(
            'Tap the circle and say it. He needs the microphone to hear you.',
            style: body,
            textAlign: TextAlign.center,
          ),
        if (_stage == RecordStage.micOff)
          Text(
            _micBlocked
                ? "The microphone is off for Tyler. Turn it on in the phone's "
                      'settings and he can hear you.'
                : "Without the microphone he can't hear you.",
            style: body,
            textAlign: TextAlign.center,
          ),
        if (_note != null)
          Text(_note!, style: body, textAlign: TextAlign.center),
      ],
    );
  }

  Widget _bottom(TextStyle note) {
    switch (_stage) {
      case RecordStage.ready || RecordStage.recording:
        return Center(
          child: _RecordControl(
            recording: _stage == RecordStage.recording,
            onTap: _stage == RecordStage.recording ? _stop : _start,
          ),
        );
      case RecordStage.micOff:
        return FilledButton(
          onPressed: _micBlocked
              ? _recorder.openSettings
              : () {
                  setState(() => _stage = RecordStage.ready);
                  unawaited(_start());
                },
          child: Text(_micBlocked ? 'Open settings' : 'Allow the microphone'),
        );
      case RecordStage.review:
        final s = _player.state;
        return Row(
          children: [
            PlayButton(
              playing: s.playing,
              onTap: s.playing ? _player.pause : _player.play,
            ),
            const SizedBox(width: Space.s12),
            Expanded(
              child: TextButton(
                onPressed: _reRecord,
                child: const Text('Re-record'),
              ),
            ),
            const SizedBox(width: Space.s12),
            FilledButton(
              onPressed: () async {
                await _player.pause();
                setState(() => _stage = RecordStage.when);
              },
              child: const Text('Keep'),
            ),
          ],
        );
      case RecordStage.when:
        return WhenStep(onChosen: _keep);
      case RecordStage.leaving:
        return LeaveChoice(
          onKeep: () => _keep(const KeepIt()),
          onThrow: _throwAway,
        );
    }
  }
}

/// ≥ 88dp. A red key with an ink dot to start, an ink square to stop:
/// shape, not colour.
class _RecordControl extends StatelessWidget {
  const _RecordControl({required this.recording, required this.onTap});

  final bool recording;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: recording ? 'Stop recording' : 'Start recording',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: Sizes.recordControl,
          height: Sizes.recordControl,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Inks.rec,
            border: Border.fromBorderSide(
              BorderSide(color: Inks.ink, width: Brutal.border + 0.5),
            ),
            boxShadow: [
              BoxShadow(
                color: Inks.ink,
                offset: Offset(Brutal.shadow, Brutal.shadow),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Container(
            width: recording ? Space.s32 - Space.s4 : Space.s24,
            height: recording ? Space.s32 - Space.s4 : Space.s24,
            decoration: BoxDecoration(
              color: Inks.ink,
              shape: recording ? BoxShape.rectangle : BoxShape.circle,
              borderRadius: recording
                  ? const BorderRadius.all(Radius.circular(Space.s4))
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// The recorder's counter: elapsed time in huge expanded figures, red
/// while the tape runs, ink when it stops.
class _Counter extends StatelessWidget {
  const _Counter({required this.elapsed, required this.live});

  final Duration elapsed;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final now = Fmt.duration(elapsed.inMilliseconds);
    final max = Fmt.duration(maxRecording.inMilliseconds);
    return Semantics(
      liveRegion: live,
      label: '$now of $max',
      excludeSemantics: true,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: chromeMaxTextScale,
        child: Text(
          now,
          textAlign: TextAlign.center,
          style: TylerType.shout.copyWith(
            fontSize: 72,
            letterSpacing: -3,
            color: live ? Inks.rec : Inks.ink,
          ),
        ),
      ),
    );
  }
}
