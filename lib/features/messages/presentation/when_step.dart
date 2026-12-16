import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/brut.dart';
import '../../delivery/domain/scheduler.dart';
import '../domain/message_actions.dart';

/// The inline step at the end of every create route:
/// "Let him decide" (primary), "Pick a time", "Just keep it".
class WhenStep extends ConsumerStatefulWidget {
  const WhenStep({super.key, required this.onChosen});

  final Future<void> Function(When when) onChosen;

  @override
  ConsumerState<WhenStep> createState() => _WhenStepState();
}

class _WhenStepState extends ConsumerState<WhenStep> {
  bool _deciding = false;
  int _window = 1;
  bool _busy = false;
  String? _error;

  static const _labels = ['3 days', '1 week', '2 weeks', '1 month'];

  Future<void> _choose(When when) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.onChosen(when);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickTime() async {
    final now = ref.read(clockProvider)();
    final day = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
      helpText: 'Which day?',
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now.add(const Duration(hours: 1))),
      helpText: 'What time?',
    );
    if (time == null || !mounted) return;
    final at = DateTime(day.year, day.month, day.day, time.hour, time.minute);
    if (!at.isAfter(ref.read(clockProvider)())) {
      unawaited(ref.read(hapticsProvider).reject());
      setState(() => _error = 'That time has already gone. Pick a later one.');
      return;
    }
    setState(() => _error = null);
    await _choose(AtTime(at));
  }

  @override
  Widget build(BuildContext context) {
    final strong = TylerType.body.copyWith(fontWeight: FontWeight.w600);
    final note = TylerType.note.copyWith(color: Inks.grey);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'When does he bring it back?',
          style: TylerType.display.copyWith(fontSize: 26, height: 1.0),
        ),
        const SizedBox(height: Space.s24),
        if (!_deciding)
          FilledButton(
            onPressed: _busy ? null : () => setState(() => _deciding = true),
            child: const Text('Let him decide'),
          )
        else ...[
          Brut(
            color: Inks.acid,
            padding: const EdgeInsets.fromLTRB(
              Space.s16,
              Space.s12 + 2,
              Space.s16,
              Space.s12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('LET HIM DECIDE', style: TylerType.label),
                const SizedBox(height: Space.s8),
                Text(
                  'Somewhere in the next ${_labels[_window]}. Never at night. '
                  "You won't know when.",
                  style: strong,
                ),
                Slider(
                  value: _window.toDouble(),
                  max: (decideWindows.length - 1).toDouble(),
                  divisions: decideWindows.length - 1,
                  label: _labels[_window],
                  semanticFormatterCallback: (v) => _labels[v.round()],
                  onChanged: (v) {
                    if (v.round() == _window) return;
                    unawaited(ref.read(hapticsProvider).clockTick());
                    setState(() => _window = v.round());
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final l in [_labels.first, _labels.last])
                      Text(l.toUpperCase(), style: TylerType.label),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.s16),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Inks.ink,
              foregroundColor: Inks.acid,
            ),
            onPressed: _busy
                ? null
                : () => _choose(LetHimDecide(decideWindows[_window])),
            child: const Text('Hand it over'),
          ),
        ],
        const SizedBox(height: Space.s12),
        OutlinedButton(
          onPressed: _busy ? null : _pickTime,
          child: const Text('Pick a time'),
        ),
        if (_error != null) ...[
          const SizedBox(height: Space.s8),
          Text(_error!, style: note),
        ],
        const SizedBox(height: Space.s4),
        TextButton(
          onPressed: _busy ? null : () => _choose(const KeepIt()),
          child: const Text('Just keep it'),
        ),
        const SizedBox(height: Space.s8),
        Text(
          "When it's time, he taps you with a notification. That's all he "
          'asks the phone for.',
          style: note,
        ),
      ],
    );
  }
}

/// Back while there is something unsaved: one inline choice.
class LeaveChoice extends StatelessWidget {
  const LeaveChoice({super.key, required this.onKeep, required this.onThrow});

  final VoidCallback onKeep;
  final VoidCallback onThrow;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Leaving. What about this one?',
          style: TylerType.display.copyWith(fontSize: 22, height: 1.0),
        ),
        const SizedBox(height: Space.s16),
        FilledButton(onPressed: onKeep, child: const Text('Keep it')),
        const SizedBox(height: Space.s12),
        OutlinedButton(onPressed: onThrow, child: const Text('Throw it away')),
      ],
    );
  }
}
