import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tyler/core/audio/player.dart';
import 'package:tyler/core/providers.dart';
import 'package:tyler/core/router/messenger.dart';
import 'package:tyler/core/router/router.dart';
import 'package:tyler/core/theme/theme.dart';
import 'package:tyler/features/messages/data/database.dart';
import 'package:tyler/features/messages/presentation/home_screen.dart';
import 'package:tyler/features/messages/presentation/message_providers.dart';
import 'package:tyler/features/record/data/recorder.dart';
import 'package:tyler/features/settings/data/settings_repository.dart';

import 'fakes.dart';

/// Saturday 24 Oct 2026, 21:40. Every golden is taken at this moment.
final fixedNow = DateTime(2026, 10, 24, 21, 40);

bool _fontsLoaded = false;

/// Loads the bundled fonts and Material icons so goldens show real type.
Future<void> loadFonts() async {
  if (_fontsLoaded) return;
  _fontsLoaded = true;
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final p in paths) {
      final bytes = File(p).readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  await load(TylerType.hisFamily, ['assets/fonts/ArchivoExpanded-Black.ttf']);
  await load(TylerType.yoursFamily, [
    'assets/fonts/Archivo-Regular.ttf',
    'assets/fonts/Archivo-Medium.ttf',
    'assets/fonts/Archivo-SemiBold.ttf',
    'assets/fonts/Archivo-ExtraBold.ttf',
  ]);
  await load(TylerType.monoFamily, [
    'assets/fonts/IBMPlexMono-Medium.ttf',
    'assets/fonts/IBMPlexMono-SemiBold.ttf',
  ]);
  final root =
      Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable)
          .parent
          .parent
          .parent
          .parent
          .parent
          .parent
          .path;
  final icons = File(
    '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (icons.existsSync()) await load('MaterialIcons', [icons.path]);
}

/// Everything a screen might need, faked.
class Rig {
  Rig({
    List<Message> messages = const [],
    FakePlayer? player,
    FakeRecorder? recorder,
    this.exact = true,
    Map<String, String> secrets = const {},
  }) : messages = [...messages],
       player = player ?? FakePlayer(),
       recorder = recorder ?? FakeRecorder(),
       notifications = FakeNotificationService(exact: exact),
       secretStore = MemorySecretStore(secrets),
       db = AppDatabase(
         DatabaseConnection(
           NativeDatabase.memory(),
           closeStreamsSynchronously: true,
         ),
       ),
       audioDir = Directory.systemTemp.createTempSync('tyler_test');

  final List<Message> messages;
  final FakePlayer player;
  final FakeRecorder recorder;
  final FakeNotificationService notifications;
  final MemorySecretStore secretStore;
  final AppDatabase db;
  final Directory audioDir;
  final bool exact;

  /// When true, lists come from the in-memory database instead of [messages]
  /// so interactions show up on screen.
  bool live = false;

  List<Override> get overrides => [
    databaseProvider.overrideWithValue(db),
    clockProvider.overrideWithValue(() => fixedNow),
    notificationServiceProvider.overrideWithValue(notifications),
    secretStoreProvider.overrideWithValue(secretStore),
    exactAlarmsProvider.overrideWith((ref) async => exact),
    playerFactoryProvider.overrideWithValue(() => player),
    recorderFactoryProvider.overrideWithValue(() => recorder),
    audioDirProvider.overrideWithValue(() async => audioDir),
    if (!live) ...[
      messageListProvider.overrideWith((ref) => Stream.value(messages)),
      messageProvider.overrideWith(
        (ref, id) =>
            Stream.value(messages.where((m) => m.id == id).firstOrNull),
      ),
    ],
  ];
}

/// Sets a 360×800dp phone at the given font scale.
void phone(WidgetTester tester, {double textScale = 1}) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Pumps [screen] as a route on top of Home, as the app would show it.
/// Pass no screen to show Home itself.
Future<void> pumpScreen(
  WidgetTester tester,
  Rig rig, {
  Widget? screen,
  double textScale = 1,
  bool reduceMotion = false,
  int settleMs = 1200,
}) async {
  await loadFonts();
  phone(tester, textScale: textScale);
  final router = GoRouter(
    initialLocation: screen == null ? '/' : '/screen',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const HomeScreen(),
        routes: [
          if (screen != null)
            GoRoute(path: 'screen', builder: (_, _) => screen),
          GoRoute(path: 'settings', builder: (_, _) => const SizedBox()),
          GoRoute(path: 'record', builder: (_, _) => const SizedBox()),
          GoRoute(path: 'write', builder: (_, _) => const SizedBox()),
          GoRoute(
            path: 'message/:id',
            builder: (_, _) => const SizedBox(),
            routes: [
              GoRoute(path: 'when', builder: (_, _) => const SizedBox()),
            ],
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [...rig.overrides, routerProvider.overrideWithValue(router)],
      child: Consumer(
        builder: (context, ref, _) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: reduceMotion),
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            theme: buildTylerTheme(),
            routerConfig: router,
            scaffoldMessengerKey: ref.watch(messengerKeyProvider),
          ),
        ),
      ),
    ),
  );
  await settle(tester, settleMs);
}

/// Pumps a fixed time: screens with the filling burn never "settle".
Future<void> settle(WidgetTester tester, [int ms = 1200]) async {
  for (var t = 0; t < ms; t += 100) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Builds a message for fixtures.
Message msg(
  String id, {
  MessageKind kind = MessageKind.voice,
  required Duration age,
  String? body,
  int? durationMs,
  VoiceStatus voice = VoiceStatus.none,
  String? voiceError,
  DeliveryMode mode = DeliveryMode.keep,
  DateTime? deliverAt,
  DateTime? deliveredAt,
  Outcome? outcome,
  bool withAudio = true,
  bool withTyler = false,
}) {
  return Message(
    id: id,
    kind: kind,
    createdAt: fixedNow.subtract(age),
    body: body,
    durationMs: kind == MessageKind.voice ? (durationMs ?? 42000) : null,
    originalAudioPath: kind == MessageKind.voice && withAudio
        ? '/audio/$id.m4a'
        : null,
    tylerAudioPath: withTyler ? '/audio/$id.tyler.mp3' : null,
    voiceStatus: voice,
    voiceError: voiceError,
    deliveryMode: mode,
    windowDays: mode == DeliveryMode.random ? 7 : null,
    deliverAt: deliverAt,
    deliveredAt: deliveredAt,
    outcome: outcome,
    notificationId: 1,
  );
}

/// A fake player already part-way through.
FakePlayer playerAt(double progress, {bool playing = true}) {
  return FakePlayer()..set(
    PlayerState(
      playing: playing,
      position: Duration(milliseconds: (42000 * progress).round()),
      duration: const Duration(seconds: 42),
    ),
  );
}

/// Microphone fixtures.
FakeRecorder recorderWith(MicAccess access) => FakeRecorder(access: access);
