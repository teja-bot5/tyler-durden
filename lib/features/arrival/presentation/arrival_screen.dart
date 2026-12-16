import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/audio/player.dart';
import '../../../core/providers.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/brut.dart';
import '../../../core/widgets/burn.dart';
import '../../../core/widgets/overprint.dart';
import '../../../core/widgets/paper_text_button.dart';
import '../../../core/widgets/stencil.dart';
import '../../messages/data/database.dart';
import '../../messages/domain/message_actions.dart';
import '../../messages/domain/slip_words.dart';
import '../../messages/presentation/message_providers.dart';
import '../../voice/domain/voice_pipeline.dart';
import 'arrival_lines.dart';

enum ArrivalStage { before, playing, after }

/// He's here. Will I listen?
class ArrivalScreen extends ConsumerWidget {
  const ArrivalScreen({super.key, required this.id, this.initialStage});

  final String id;

  @visibleForTesting
  final ArrivalStage? initialStage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final message = ref.watch(messageProvider(id));
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Inks.ink.withAlpha(0),
        systemNavigationBarColor: Inks.ink.withAlpha(0),
      ),
      child: Scaffold(
        backgroundColor: Inks.ink,
        body: SafeArea(
          child: switch (message) {
            AsyncData(value: final m?) => _Arrival(
              message: m,
              initialStage: initialStage,
            ),
            AsyncData() || AsyncError() => const _Gone(),
            _ => const SizedBox.shrink(),
          },
        ),
      ),
    );
  }
}

class _Gone extends StatelessWidget {
  const _Gone();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(Space.margin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Stencil("It's gone.", color: Inks.acid),
          const SizedBox(height: Space.s16),
          Text(
            'You threw this one away.',
            style: TylerType.body.copyWith(color: Inks.nightGrey),
          ),
          const Spacer(),
          PaperTextButton(
            label: 'Back',
            color: Inks.paper,
            onPressed: () => context.go('/'),
          ),
        ],
      ),
    );
  }
}

class _Arrival extends ConsumerStatefulWidget {
  const _Arrival({required this.message, this.initialStage});

  final Message message;
  final ArrivalStage? initialStage;

  @override
  ConsumerState<_Arrival> createState() => _ArrivalState();
}

class _ArrivalState extends ConsumerState<_Arrival>
    with SingleTickerProviderStateMixin {
  late final Player _player;
  late final AnimationController _scan = AnimationController(
    vsync: this,
    duration: Motion.scan + Motion.scanSettle,
  );
  StreamSubscription<PlayerState>? _sub;
  late ArrivalStage _stage = widget.initialStage ?? ArrivalStage.before;
  bool _loaded = false;
  bool _reduced = false;
  String? _error;

  /// His voice if made; your voice made rough otherwise; none for text.
  ({String path, double pitch})? get _source {
    final m = widget.message;
    final his = m.tylerAudioPath;
    if (his != null) return (path: his, pitch: 1);
    final yours = m.originalAudioPath;
    if (yours != null) return (path: yours, pitch: offlinePitch);
    return null;
  }

  @override
  void initState() {
    super.initState();
    _player = ref.read(playerFactoryProvider)();
    _sub = _player.states.listen((s) {
      if (!mounted) return;
      setState(() {
        if (s.completed && _stage == ArrivalStage.playing) {
          _stage = ArrivalStage.after;
        }
      });
    });
    final id = widget.message.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(ref.read(hapticsProvider).longPress());
      unawaited(ref.read(messageActionsProvider).markArrived(id));
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (_scan.isAnimating || _scan.isCompleted) return;
    _reduced = reduced;
    if (widget.initialStage != null) {
      _scan.value = 1;
    } else {
      _scan.duration = reduced
          ? Motion.reducedFade
          : Motion.scan + Motion.scanSettle;
      unawaited(_scan.forward());
    }
  }

  @override
  void dispose() {
    _scan.dispose();
    unawaited(_sub?.cancel());
    unawaited(_player.dispose());
    super.dispose();
  }

  Future<void> _tapBurn() async {
    final source = _source;
    if (source == null) return;
    try {
      if (_player.state.playing) {
        await _player.pause();
        return;
      }
      if (!_loaded) {
        await _player.load(source.path, pitch: source.pitch);
        _loaded = true;
      }
      await _player.play();
      if (mounted) setState(() => _stage = ArrivalStage.playing);
    } on Object {
      unawaited(ref.read(hapticsProvider).reject());
      if (mounted) {
        setState(() {
          _error = "It won't play. Your words are below.";
          _stage = ArrivalStage.after;
        });
      }
    }
  }

  Future<void> _decide(Outcome outcome) async {
    await ref
        .read(messageActionsProvider)
        .setOutcome(widget.message.id, outcome);
    if (mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(clockProvider)();
    final m = widget.message;
    final textOnly = _source == null;
    final shout = _stage != ArrivalStage.after;
    final after = _stage == ArrivalStage.after || textOnly;
    return AnimatedBuilder(
      animation: _scan,
      builder: (context, _) {
        final ms = _scan.value * _scan.duration!.inMilliseconds;
        final scanning = !_reduced && ms < Motion.scan.inMilliseconds;
        final frame = (ms / (Motion.scan.inMilliseconds / Motion.scanFrames))
            .floor()
            .clamp(0, Motion.scanFrames);
        final printed = scanning ? (frame + 1) / Motion.scanFrames : 1.0;
        final settle = ms - Motion.scan.inMilliseconds;
        final slam = !_reduced && settle >= 0 && settle < 33;
        final bloodIn = _reduced || settle >= 66;
        final page = LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: Space.s48),
                      if (shout)
                        Visibility.maintain(
                          visible: !scanning,
                          child: Transform.scale(
                            scale: slam ? 1.18 : 1,
                            alignment: Alignment.topLeft,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                left: Space.margin,
                              ),
                              child: OverprintShout(
                                "He's\nhere.",
                                bloodVisible: bloodIn,
                              ),
                            ),
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Space.margin,
                          ),
                          child: Stencil(
                            hisLine(m, now),
                            style: TylerType.displayLarge,
                            color: Inks.paper,
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          Space.margin,
                          Space.s24,
                          Space.margin,
                          0,
                        ),
                        child: Text(
                          arrivalContext(m, now),
                          style: TylerType.body.copyWith(color: Inks.nightGrey),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: Space.s32),
                      // After it plays, the burn stays as the way to hear it again.
                      if (after && !textOnly && _error == null) ...[
                        _PlayControl(
                          progress: 1,
                          playing: false,
                          started: false,
                          heard: true,
                          onTap: _tapBurn,
                        ),
                        const SizedBox(height: Space.s32),
                      ],
                      if (after)
                        _After(
                          message: m,
                          error: _error,
                          textOnly: textOnly,
                          onDecide: _decide,
                        )
                      else
                        _PlayControl(
                          progress: _player.state.progress,
                          playing: _player.state.playing,
                          started: _stage == ArrivalStage.playing,
                          onTap: _tapBurn,
                        ),
                      const SizedBox(height: Space.s24),
                      if (shout)
                        Center(
                          child: PaperTextButton(
                            color: Inks.paper,
                            label: 'Not now',
                            onPressed: () => context.go('/'),
                          ),
                        ),
                      const SizedBox(height: Space.s16),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
        if (_reduced) {
          return Opacity(opacity: _scan.value, child: page);
        }
        return Stack(
          children: [
            page,
            if (scanning) Positioned.fill(child: _ScanCover(printed: printed)),
          ],
        );
      },
    );
  }
}

/// The photocopier: soap still unprinted below a tube bar.
class _ScanCover extends StatelessWidget {
  const _ScanCover({required this.printed});

  final double printed;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) {
          final top = box.maxHeight * printed;
          return Stack(
            children: [
              Positioned(
                top: top,
                left: 0,
                right: 0,
                bottom: 0,
                child: const ColoredBox(color: Inks.ink),
              ),
              Positioned(
                top: (top - Sizes.scanBar).clamp(0, box.maxHeight),
                left: 0,
                right: 0,
                height: Sizes.scanBar,
                child: const ColoredBox(color: Inks.acid),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// One tap on the burn to play; the burn becomes the progress.
class _PlayControl extends StatelessWidget {
  const _PlayControl({
    required this.progress,
    required this.playing,
    required this.started,
    required this.onTap,
    this.heard = false,
  });

  final double progress;
  final bool playing;
  final bool started;
  final bool heard;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hint = heard
        ? 'Tap to hear it again'
        : !started
        ? 'Tap to play'
        : playing
        ? 'Tap to pause'
        : 'Paused. Tap to go on';
    return Column(
      children: [
        Semantics(
          button: true,
          label: playing
              ? 'Pause'
              : heard
              ? 'Play it again'
              : 'Play his message',
          value: started ? '${(progress * 100).round()} percent' : null,
          excludeSemantics: true,
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Burn(
                  size: Sizes.burnPlay,
                  color: Inks.acid,
                  reveal: started ? progress : 1,
                  hollowRest: started,
                ),
                // The label in the middle, like a record's centre.
                SizedBox.square(
                  dimension: Space.s48 + Space.s8,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      color: Inks.paper,
                      shape: BoxShape.circle,
                      border: Border.fromBorderSide(
                        BorderSide(color: Inks.ink, width: Brutal.border),
                      ),
                    ),
                    child: Icon(
                      playing ? Icons.pause : Icons.play_arrow,
                      color: Inks.ink,
                      size: Space.s32,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Space.s12),
        Text(
          hint.toUpperCase(),
          style: TylerType.label.copyWith(color: Inks.nightGrey),
        ),
      ],
    );
  }
}

/// After play: your old line struck, then two equal choices.
class _After extends StatelessWidget {
  const _After({
    required this.message,
    required this.error,
    required this.textOnly,
    required this.onDecide,
  });

  final Message message;
  final String? error;
  final bool textOnly;
  final void Function(Outcome) onDecide;

  @override
  Widget build(BuildContext context) {
    final line = firstLine(message);
    final full = message.body?.trim();
    final choice = ButtonStyle(
      foregroundColor: const WidgetStatePropertyAll(Inks.paper),
      backgroundColor: const WidgetStatePropertyAll(Inks.ink),
      overlayColor: const WidgetStatePropertyAll(Inks.acid),
      side: const WidgetStatePropertyAll(
        BorderSide(color: Inks.paper, width: Brutal.border),
      ),
      textStyle: const WidgetStatePropertyAll(TylerType.body),
      minimumSize: const WidgetStatePropertyAll(
        Size(Sizes.target, Sizes.target),
      ),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(Radii.slip)),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.margin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (error != null) ...[
            Text(error!, style: TylerType.note.copyWith(color: Inks.paper)),
            const SizedBox(height: Space.s12),
          ],
          if (textOnly && full != null && full.isNotEmpty)
            Text(full, style: TylerType.bodyLarge.copyWith(color: Inks.paper))
          else if (line != null)
            Brut(
              color: Inks.paper,
              outline: Inks.paper,
              shadow: Inks.acid,
              padding: const EdgeInsets.all(Space.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('YOU SAID', style: TylerType.label),
                  const SizedBox(height: Space.s8),
                  Text(
                    line,
                    style: TylerType.bodyLarge.copyWith(
                      fontSize: 20,
                      decoration: TextDecoration.lineThrough,
                      decorationColor: Inks.rec,
                      decorationThickness: Sizes.strike,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: Space.s24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: choice.copyWith(
                    backgroundColor: const WidgetStatePropertyAll(Inks.acid),
                    foregroundColor: const WidgetStatePropertyAll(Inks.ink),
                  ),
                  onPressed: () => onDecide(Outcome.stillTrue),
                  child: const Text('Still true'),
                ),
              ),
              const SizedBox(width: Space.s12),
              Expanded(
                child: OutlinedButton(
                  style: choice,
                  onPressed: () => onDecide(Outcome.letGo),
                  child: const Text('Let it go'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
