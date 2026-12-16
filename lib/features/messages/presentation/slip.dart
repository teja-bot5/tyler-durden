import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/brut.dart';
import '../../../core/widgets/burn.dart';
import '../../../core/widgets/paper_text_button.dart';
import '../data/database.dart';
import '../domain/slip_words.dart';

/// One of your messages on the stack. Shows only what decides whether to
/// open it: type and duration, the date, your first line, and its state.
class Slip extends StatelessWidget {
  const Slip({
    super.key,
    required this.message,
    required this.now,
    required this.onTap,
    required this.onLongPress,
    required this.onRetryVoice,
    this.late = false,
    this.coveredBelow = 0,
  });

  final Message message;
  final DateTime now;
  final VoidCallback onTap;
  final void Function(Offset globalPosition) onLongPress;
  final VoidCallback onRetryVoice;

  /// Exact alarms are refused, so he may be a few minutes late.
  final bool late;

  /// How much of the bottom edge the next slip covers.
  final double coveredBelow;

  @override
  Widget build(BuildContext context) {
    final m = message;
    final line = firstLine(m);
    final voice = voiceWords(m);
    final showLate = late && isHolding(m);
    return Semantics(
      button: true,
      onTapHint: 'open',
      onLongPressHint: 'reschedule or delete',
      child: GestureDetector(
        onTap: onTap,
        onLongPressStart: (d) => onLongPress(d.globalPosition),
        behavior: HitTestBehavior.opaque,
        child: Brut(
          color: slipTone(m, now),
          padding: EdgeInsets.fromLTRB(
            Space.s16,
            Space.s12 + 2,
            Space.s16,
            Space.s16 + coveredBelow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${kindWords(m)} — ${saidWords(m, now)}'.toUpperCase(),
                style: TylerType.label,
              ),
              if (line != null) ...[
                const SizedBox(height: Space.s8 + 2),
                Text(
                  line,
                  style: TylerType.body.copyWith(
                    fontSize: 17,
                    height: 1.25,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: Space.s12),
              Tag(deliveryWords(m, now)),
              if (showLate) ...[
                const SizedBox(height: Space.s8),
                const Text(lateWords, style: TylerType.note),
              ],
              if (voice != null)
                _VoiceLine(
                  words: voice,
                  status: m.voiceStatus,
                  onRetry: onRetryVoice,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Making his voice" with the filling burn, or a failure with Try again.
class _VoiceLine extends StatelessWidget {
  const _VoiceLine({
    required this.words,
    required this.status,
    required this.onRetry,
  });

  final String words;
  final VoiceStatus status;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: Space.s8),
      child: Row(
        children: [
          if (status == VoiceStatus.pending) ...[
            const FillingBurn(size: Sizes.slipStatusMark - Space.s4),
            const SizedBox(width: Space.s8),
          ],
          Expanded(child: Text(words, style: TylerType.note)),
          if (status == VoiceStatus.failed)
            PaperTextButton(
              label: 'Try again',
              onPressed: onRetry,
              style: TylerType.note,
            ),
        ],
      ),
    );
  }
}
