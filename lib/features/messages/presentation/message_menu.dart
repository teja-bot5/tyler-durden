import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/messenger.dart';
import '../../../core/theme/theme.dart';
import '../domain/message_actions.dart';

/// The two things you can do to a message, everywhere (DESIGN.md §5).
enum MessageMenuAction { reschedule, delete }

const messageMenuItems = [
  PopupMenuItem(
    value: MessageMenuAction.reschedule,
    child: Text('Pick a new time'),
  ),
  PopupMenuItem(value: MessageMenuAction.delete, child: Text('Delete')),
];

/// Long-press: an anchored menu at the finger.
Future<void> showMessageMenu(
  BuildContext context,
  WidgetRef ref,
  String id,
  Offset at,
) async {
  final overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
  final choice = await showMenu<MessageMenuAction>(
    context: context,
    position: RelativeRect.fromRect(
      Rect.fromLTWH(at.dx, at.dy, 0, 0),
      Offset.zero & overlay.size,
    ),
    items: messageMenuItems,
  );
  if (choice == null || !context.mounted) return;
  await runMessageMenuAction(context, ref, id, choice);
}

Future<void> runMessageMenuAction(
  BuildContext context,
  WidgetRef ref,
  String id,
  MessageMenuAction choice,
) async {
  switch (choice) {
    case MessageMenuAction.reschedule:
      await context.push('/message/$id/when');
    case MessageMenuAction.delete:
      await deleteWithUndo(
        ref.read(messageActionsProvider),
        ref.read(messengerKeyProvider).currentState,
        id,
      );
  }
}

/// Delete is immediate, with a 5s Undo. Files go only once Undo has passed.
Future<void> deleteWithUndo(
  MessageActions actions,
  ScaffoldMessengerState? messenger,
  String id,
) async {
  final snapshot = await actions.delete(id);
  if (snapshot == null || messenger == null) return;
  messenger.hideCurrentSnackBar();
  var undone = false;
  final controller = messenger.showSnackBar(
    SnackBar(
      content: const Text('Deleted.'),
      duration: Motion.undo,
      persist: false,
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () {
          undone = true;
          unawaited(actions.undoDelete(snapshot));
        },
      ),
    ),
  );
  await controller.closed;
  if (!undone) await actions.purgeFiles(snapshot);
}
