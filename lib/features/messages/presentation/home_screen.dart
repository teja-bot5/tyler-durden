import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/brut.dart';
import '../../../core/widgets/mark.dart';
import '../../../core/widgets/overlap.dart';
import '../../../core/widgets/stencil.dart';
import '../../../core/widgets/talk_bar.dart';
import '../../../core/widgets/tape.dart';
import '../data/database.dart';
import '../domain/message_actions.dart';
import '../domain/slip_words.dart';
import 'message_menu.dart';
import 'message_providers.dart';
import 'slip.dart';

/// The one place. What do I want to say now?
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Local data arrives at once; until then, the frame shows without slips.
    final messages = ref.watch(messageListProvider).value ?? const [];
    final tape = tapeLine(messages);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Inks.ink.withAlpha(0),
        systemNavigationBarColor: Inks.ink.withAlpha(0),
      ),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _TopBar(holding: tape != null),
              Expanded(
                child: messages.isEmpty
                    ? const _FirstRun()
                    : _Stack(messages: messages, tape: tape),
              ),
              const _Actions(),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.holding});

  final bool holding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.margin,
        Space.s8,
        Space.margin,
        Space.s4,
      ),
      child: SizedBox(
        height: Space.s48 + Space.s8,
        child: Row(
          children: [
            if (portraitBuild) ...[
              const TylerMark(size: Sizes.markSmall),
              const SizedBox(width: Space.s12),
            ],
            Expanded(
              child: Semantics(
                header: true,
                child: Stencil(
                  'Tyler',
                  style: TylerType.display.copyWith(fontSize: 28),
                  maxLines: 1,
                ),
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'More',
              offset: const Offset(0, Space.s48 + Space.s8),
              onSelected: (_) => context.push('/settings'),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'settings', child: Text('Settings')),
              ],
              child: const Brut(
                radius: Radii.chip + Space.s4,
                child: SizedBox.square(
                  dimension: Space.s48 - Space.s4,
                  child: Icon(Icons.more_vert, color: Inks.ink),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FirstRun extends StatelessWidget {
  const _FirstRun();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.margin,
        Space.s16,
        Space.margin + Brutal.shadow,
        0,
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: Brut(
          padding: const EdgeInsets.all(Space.margin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('EMPTY — FOR NOW', style: TylerType.label),
              const SizedBox(height: Space.s12),
              Text(
                "The first thing you say goes here. He'll hold it until "
                "you've forgotten it.",
                style: TylerType.body.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stack extends ConsumerWidget {
  const _Stack({required this.messages, required this.tape});

  final List<Message> messages;
  final String? tape;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    final late = !(ref.watch(exactAlarmsProvider).value ?? true);
    final landing = ref.watch(landingProvider);
    final landed = ref.read(landingProvider.notifier);
    final tape = this.tape;
    // His block: top gap, padding, label, two rows of his capitals, then
    // room for its shadow and a gap before the first slip.
    final scale = MediaQuery.textScalerOf(
      context,
    ).clamp(maxScaleFactor: tapeMaxTextScale);
    final tapeRoom =
        Space.s8 +
        Space.s12 +
        Space.s8 +
        Space.s16 +
        Brutal.border * 2 +
        scale.scale(TylerType.label.fontSize! * 1.3 + 26 * 2) +
        Space.s24;
    return Stack(
      children: [
        ListView.builder(
          padding: EdgeInsets.fromLTRB(
            Space.margin,
            tape == null ? Space.s16 : tapeRoom,
            Space.margin + Brutal.shadow,
            Space.s24,
          ),
          itemCount: messages.length,
          itemBuilder: (context, i) {
            final m = messages[i];
            final last = i == messages.length - 1;
            final slip = Slip(
              key: ValueKey(m.id),
              message: m,
              now: now,
              late: late,
              coveredBelow: last ? 0 : Space.s16,
              onTap: () => context.push('/message/${m.id}'),
              onLongPress: (at) => showMessageMenu(context, ref, m.id, at),
              onRetryVoice: () =>
                  ref.read(messageActionsProvider).retryVoice(m.id),
            );
            return Overlap(
              overlap: last ? 0 : Space.s16,
              child: m.id == landing
                  ? _Landing(onDone: landed.clear, child: slip)
                  : slip,
            );
          },
        ),
        if (tape != null)
          Positioned(
            top: Space.s8,
            left: Space.margin,
            right: Space.margin + Brutal.shadow,
            child: Tape(line: tape),
          ),
      ],
    );
  }
}

/// The Landing: a new slip drops onto the stack.
class _Landing extends StatefulWidget {
  const _Landing({required this.child, required this.onDone});

  final Widget child;
  final VoidCallback onDone;

  @override
  State<_Landing> createState() => _LandingState();
}

class _LandingState extends State<_Landing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drop = AnimationController(
    vsync: this,
    duration: Motion.landing,
  );

  @override
  void initState() {
    super.initState();
    _drop.forward().whenCompleteOrCancel(widget.onDone);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) _drop.value = 1;
  }

  @override
  void dispose() {
    _drop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(parent: _drop, curve: Motion.yours);
    return AnimatedBuilder(
      animation: curve,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, -Space.s72 * (1 - curve.value)),
        child: Opacity(opacity: curve.value, child: child),
      ),
      child: widget.child,
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.margin,
        Space.s12,
        Space.margin + Brutal.shadow,
        Space.s16 + Brutal.shadow,
      ),
      child: Row(
        children: [
          Expanded(child: TalkBar(onTap: () => context.push('/record'))),
          const SizedBox(width: Space.s12 + Brutal.shadow),
          Semantics(
            button: true,
            label: 'Write it down',
            excludeSemantics: true,
            child: Tooltip(
              message: 'Write it down',
              child: GestureDetector(
                onTap: () => context.push('/write'),
                behavior: HitTestBehavior.opaque,
                child: const Brut(
                  radius: Radii.key,
                  child: SizedBox.square(
                    dimension: Sizes.talkBar,
                    child: Icon(Icons.edit, color: Inks.ink, size: 24),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
