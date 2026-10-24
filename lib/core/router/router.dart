import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/arrival/presentation/arrival_screen.dart';
import '../../features/messages/presentation/home_screen.dart';
import '../../features/messages/presentation/message_screen.dart';
import '../../features/record/presentation/record_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/write/presentation/write_screen.dart';

/// Where the app opens: Home, or an arrival when a notification started it.
final initialLocationProvider = Provider<String>((ref) => '/');

/// Every route sits on Home, so back from a cold-started arrival lands there.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: ref.watch(initialLocationProvider),
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const HomeScreen(),
        routes: [
          GoRoute(path: 'record', builder: (_, _) => const RecordScreen()),
          GoRoute(path: 'write', builder: (_, _) => const WriteScreen()),
          GoRoute(
            path: 'message/:id',
            builder: (_, s) => MessageScreen(id: s.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'when',
                builder: (_, s) =>
                    RescheduleScreen(id: s.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: 'arrival/:id',
            builder: (_, s) => ArrivalScreen(id: s.pathParameters['id']!),
          ),
          GoRoute(path: 'settings', builder: (_, _) => const SettingsScreen()),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
