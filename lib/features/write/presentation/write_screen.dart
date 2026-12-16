import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme.dart';
import '../../messages/domain/message_actions.dart';
import '../../messages/presentation/when_step.dart';

/// Text messages stop here (keeps free credits usable).
const maxTextLength = 1000;

enum WriteStage { writing, when, leaving }

/// What am I saying? Typed in Courier on stock, like a slip being filled in.
class WriteScreen extends ConsumerStatefulWidget {
  const WriteScreen({super.key, this.initialText, this.initialStage});

  @visibleForTesting
  final String? initialText;

  @visibleForTesting
  final WriteStage? initialStage;

  @override
  ConsumerState<WriteScreen> createState() => _WriteScreenState();
}

class _WriteScreenState extends ConsumerState<WriteScreen> {
  late final _controller = TextEditingController(text: widget.initialText);
  late WriteStage _stage = widget.initialStage ?? WriteStage.writing;
  final _id = newMessageId();
  bool _leaveNow = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _text => _controller.text.trim();

  Future<void> _keep(When when) async {
    await ref
        .read(messageActionsProvider)
        .keep(Draft.text(id: _id, text: _text), when);
    _leave();
  }

  void _leave() {
    if (!mounted) return;
    setState(() => _leaveNow = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.pop();
    });
  }

  void _onBack() {
    setState(() {
      _stage = switch (_stage) {
        WriteStage.leaving => WriteStage.writing,
        _ => WriteStage.leaving,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final note = TylerType.note.copyWith(color: Inks.stock);
    return PopScope(
      canPop: _leaveNow || (_stage == WriteStage.writing && _text.isEmpty),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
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
                        Expanded(child: Text('Write it down', style: note)),
                        Text(
                          '${_controller.text.length} / $maxTextLength',
                          style: note,
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: _Sheet(
                    controller: _controller,
                    editable: _stage == WriteStage.writing,
                  ),
                ),
                const SizedBox(height: Space.s16),
                Flexible(
                  child: SingleChildScrollView(
                    child: switch (_stage) {
                      WriteStage.writing => FilledButton(
                        onPressed: _text.isEmpty
                            ? null
                            : () {
                                FocusScope.of(context).unfocus();
                                setState(() => _stage = WriteStage.when);
                              },
                        child: const Text('Keep'),
                      ),
                      WriteStage.when => WhenStep(onChosen: _keep),
                      WriteStage.leaving => LeaveChoice(
                        onKeep: _text.isEmpty
                            ? _leave
                            : () => unawaited(_keep(const KeepIt())),
                        onThrow: _leave,
                      ),
                    },
                  ),
                ),
                const SizedBox(height: Space.s16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.controller, required this.editable});

  final TextEditingController controller;
  final bool editable;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Inks.stock,
        borderRadius: BorderRadius.all(Radius.circular(Radii.slip)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Space.margin),
        child: TextField(
          controller: controller,
          readOnly: !editable,
          autofocus: editable,
          maxLength: maxTextLength,
          maxLines: null,
          expands: true,
          textAlignVertical: TextAlignVertical.top,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          style: TylerType.body,
          cursorColor: Inks.toner,
          decoration: const InputDecoration(
            hintText: 'Say it here. He keeps it.',
            counterText: '',
            border: InputBorder.none,
          ),
        ),
      ),
    );
  }
}
