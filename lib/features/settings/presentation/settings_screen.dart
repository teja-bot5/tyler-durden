import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../core/router/messenger.dart';
import '../../../core/theme/theme.dart';
import '../../../core/util/format.dart';
import '../../messages/domain/message_actions.dart';
import '../data/settings_repository.dart';

/// Both secrets, read once per visit to show them masked.
final _secretsProvider = FutureProvider.autoDispose<(String?, String?)>((
  ref,
) async {
  final settings = ref.watch(settingsRepositoryProvider);
  return (await settings.apiKey(), await settings.voiceId());
});

/// A plain list in your voice. Every row works.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final secrets = ref.watch(_secretsProvider).value;
    final settings = ref.read(settingsRepositoryProvider);
    final note = TylerType.note.copyWith(color: Inks.stock);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Settings',
          style: TylerType.title.copyWith(color: Inks.stock),
        ),
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.margin,
              Space.s8,
              Space.margin,
              Space.s16,
            ),
            child: Text(
              'Everything stays on this phone. Your key goes only to '
              'ElevenLabs, to make his voice.',
              style: note,
            ),
          ),
          ListTile(
            title: const Text('Your ElevenLabs key'),
            subtitle: Text(maskSecret(secrets?.$1)),
            onTap: () async {
              final value = await showSecretDialog(
                context,
                title: 'Your ElevenLabs key',
                hint: 'sk_…',
                help: 'Free at elevenlabs.io: Developers, then API keys.',
                obscure: true,
              );
              if (value == null) return;
              await settings.setApiKey(value);
              ref.invalidate(_secretsProvider);
            },
          ),
          const Divider(),
          ListTile(
            title: const Text("Tyler's voice ID"),
            subtitle: Text(
              secrets?.$2?.isNotEmpty == true ? secrets!.$2! : 'Not set',
            ),
            onTap: () async {
              final value = await showSecretDialog(
                context,
                title: "Tyler's voice ID",
                hint: 'Voice ID',
                help: 'Make him in ElevenLabs Voice Design, save, copy the ID.',
                initial: secrets?.$2,
              );
              if (value == null) return;
              await settings.setVoiceId(value);
              ref.invalidate(_secretsProvider);
            },
          ),
          const Divider(),
          ListTile(
            title: const Text('Bring one back in 2 minutes'),
            subtitle: const Text('A real test. Close the app and wait.'),
            onTap: () async {
              final messenger = ref.read(messengerKeyProvider).currentState;
              final at = await ref.read(messageActionsProvider).testArrival();
              messenger
                ?..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(content: Text("He'll be back at ${Fmt.clock(at)}.")),
                );
            },
          ),
          const Divider(),
          ListTile(
            title: const Text('About and licences'),
            subtitle: const Text('Code: MIT. Fonts: SIL Open Font License.'),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'Tyler Durden',
              applicationLegalese:
                  'Leave yourself something. He brings it back when '
                  "you've forgotten it.\n\nCode: MIT. Fonts: Big Shoulders "
                  'Stencil Display and Courier Prime, SIL Open Font License '
                  '1.1.\n\nNo accounts, no analytics, no ads.',
            ),
          ),
        ],
      ),
    );
  }
}

/// The one dialog in the app: edit a secret. Returns null when cancelled;
/// an empty value clears it.
Future<String?> showSecretDialog(
  BuildContext context, {
  required String title,
  required String hint,
  required String help,
  bool obscure = false,
  String? initial,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _SecretDialog(
      title: title,
      hint: hint,
      help: help,
      obscure: obscure,
      initial: initial,
    ),
  );
}

class _SecretDialog extends StatefulWidget {
  const _SecretDialog({
    required this.title,
    required this.hint,
    required this.help,
    required this.obscure,
    this.initial,
  });

  final String title;
  final String hint;
  final String help;
  final bool obscure;
  final String? initial;

  @override
  State<_SecretDialog> createState() => _SecretDialogState();
}

class _SecretDialogState extends State<_SecretDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final action = TextButton.styleFrom(foregroundColor: Inks.toner);
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            obscureText: widget.obscure,
            autocorrect: false,
            enableSuggestions: false,
            style: TylerType.body,
            decoration: InputDecoration(
              hintText: widget.hint,
              border: const UnderlineInputBorder(
                borderSide: BorderSide(color: Inks.toner),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Inks.toner, width: 2),
              ),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Inks.toner),
              ),
            ),
          ),
          const SizedBox(height: Space.s12),
          Text(
            '${widget.help} Save it empty to remove it.',
            style: TylerType.note,
          ),
        ],
      ),
      actions: [
        TextButton(
          style: action,
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Inks.toner,
            foregroundColor: Inks.stock,
          ),
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
