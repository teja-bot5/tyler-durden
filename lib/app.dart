import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers.dart';
import 'core/router/messenger.dart';
import 'core/router/router.dart';
import 'core/theme/theme.dart';
import 'core/widgets/splice.dart';
import 'features/messages/domain/message_actions.dart';

/// MaterialApp.router with the one theme, the router and the Splice.
class TylerApp extends ConsumerStatefulWidget {
  const TylerApp({super.key, this.splice = true});

  /// The Splice plays on a cold start to Home only.
  final bool splice;

  @override
  ConsumerState<TylerApp> createState() => _TylerAppState();
}

class _TylerAppState extends ConsumerState<TylerApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    // Back from the system settings, or from a notification while away.
    ref.invalidate(exactAlarmsProvider);
    unawaited(ref.read(messageActionsProvider).reconcile());
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Tyler Durden',
      debugShowCheckedModeBanner: false,
      theme: buildTylerTheme(),
      routerConfig: ref.watch(routerProvider),
      scaffoldMessengerKey: ref.watch(messengerKeyProvider),
      builder: (context, child) =>
          SpliceGate(enabled: widget.splice, child: child!),
    );
  }
}
