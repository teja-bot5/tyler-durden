import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/providers.dart';
import 'core/router/router.dart';
import 'features/delivery/data/notification_service.dart';
import 'features/messages/data/open_database.dart';
import 'features/messages/domain/message_actions.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_fontLicences);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  final db = await openAppDatabase();
  final notifications = LocalNotificationService();
  ProviderContainer? container;
  await notifications.init(
    onTap: (id) => container?.read(routerProvider).go('/arrival/$id'),
  );
  final launchId = await notifications.launchMessageId();

  final app = container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      notificationServiceProvider.overrideWithValue(notifications),
      if (launchId != null)
        initialLocationProvider.overrideWithValue('/arrival/$launchId'),
    ],
  );

  // Catch up on what happened while closed, then finish any voice in flight.
  unawaited(() async {
    await app.read(messageActionsProvider).reconcile();
    await app.read(voicePipelineProvider).resumePending();
  }());

  runApp(
    UncontrolledProviderScope(
      container: app,
      child: TylerApp(splice: launchId == null),
    ),
  );
}

Stream<LicenseEntry> _fontLicences() async* {
  final ofl = await rootBundle.loadString('assets/fonts/OFL.txt');
  yield LicenseEntryWithLineBreaks([
    'Big Shoulders Stencil Display',
    'Courier Prime',
  ], ofl);
}
