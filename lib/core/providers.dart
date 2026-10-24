import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../features/delivery/data/notification_service.dart';
import '../features/messages/data/message_repository.dart';
import '../features/record/data/recorder.dart';
import '../features/settings/data/settings_repository.dart';
import '../features/voice/data/elevenlabs_client.dart';
import '../features/voice/domain/voice_pipeline.dart';
import 'audio/player.dart';
import 'haptics/haptics.dart';

/// The time, injectable so tests and goldens are stable.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final randomProvider = Provider<Random>((ref) => Random());

/// Overridden in `main` with the opened database.
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);

final messageRepositoryProvider = Provider<MessageRepository>(
  (ref) => MessageRepository(ref.watch(databaseProvider)),
);

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => LocalNotificationService(),
);

final secretStoreProvider = Provider<SecretStore>((ref) => SecureSecretStore());

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(secretStoreProvider)),
);

final hapticsProvider = Provider<Haptics>((ref) => const Haptics());

/// Where recordings and his voice live.
final audioDirProvider = Provider<Future<Directory> Function()>((ref) {
  return () async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}${Platform.pathSeparator}audio');
    if (!dir.existsSync()) await dir.create(recursive: true);
    return dir;
  };
});

final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final elevenLabsClientProvider = Provider<ElevenLabsClient>(
  (ref) => ElevenLabsClient(ref.watch(httpClientProvider)),
);

final voicePipelineProvider = Provider<VoicePipeline>(
  (ref) => VoicePipeline(
    messages: ref.watch(messageRepositoryProvider),
    settings: ref.watch(settingsRepositoryProvider),
    client: ref.watch(elevenLabsClientProvider),
    audioDir: ref.watch(audioDirProvider),
  ),
);

/// A fresh player per screen; the screen disposes it.
final playerFactoryProvider = Provider<Player Function()>(
  (ref) => JustAudioPlayer.new,
);

/// A fresh recorder per record screen; the screen disposes it.
final recorderFactoryProvider = Provider<Recorder Function()>(
  (ref) => DeviceRecorder.new,
);

/// Whether exact alarms are allowed. Refreshed after asking and on resume.
final exactAlarmsProvider = FutureProvider<bool>(
  (ref) => ref.watch(notificationServiceProvider).canScheduleExact(),
);
