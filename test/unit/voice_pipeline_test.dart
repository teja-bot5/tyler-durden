import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tyler/features/messages/data/message_repository.dart';
import 'package:tyler/features/settings/data/settings_repository.dart';
import 'package:tyler/features/voice/data/elevenlabs_client.dart';
import 'package:tyler/features/voice/domain/voice_pipeline.dart';

void main() {
  late AppDatabase db;
  late MessageRepository repo;
  late Directory dir;
  late File recording;
  late List<http.BaseRequest> requests;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = MessageRepository(db);
    dir = await Directory.systemTemp.createTemp('tyler');
    recording = File('${dir.path}/v.m4a')..writeAsBytesSync([1, 2, 3]);
    requests = [];
    await repo.put(
      Message(
        id: 'v',
        kind: MessageKind.voice,
        createdAt: DateTime(2026, 10, 13),
        originalAudioPath: recording.path,
        durationMs: 30000,
        voiceStatus: VoiceStatus.pending,
        deliveryMode: DeliveryMode.keep,
      ),
    );
    await repo.put(
      Message(
        id: 't',
        kind: MessageKind.text,
        createdAt: DateTime(2026, 10, 13),
        body: 'Call your brother.',
        voiceStatus: VoiceStatus.pending,
        deliveryMode: DeliveryMode.keep,
      ),
    );
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  VoicePipeline pipeline(
    Future<http.Response> Function(http.Request) handler, {
    Map<String, String> secrets = const {
      'elevenlabs_api_key': 'sk_test',
      'tyler_voice_id': 'voice123',
    },
    Duration timeout = const Duration(seconds: 5),
  }) {
    return VoicePipeline(
      messages: repo,
      settings: SettingsRepository(MemorySecretStore(secrets)),
      client: ElevenLabsClient(
        MockClient((r) {
          requests.add(r);
          return handler(r);
        }),
        timeout: timeout,
      ),
      audioDir: () async => dir,
    );
  }

  Future<http.Response> success(http.Request r) async {
    if (r.url.path == '/v1/speech-to-text') {
      return http.Response(jsonEncode({'text': 'Quit the job.'}), 200);
    }
    return http.Response.bytes([0xFF, 0xFB, 0x90], 200);
  }

  test('voice: transcribes, speaks, saves the mp3, marks ready', () async {
    await pipeline(success).run('v');
    final m = (await repo.get('v'))!;
    expect(m.voiceStatus, VoiceStatus.ready);
    expect(m.body, 'Quit the job.');
    expect(File(m.tylerAudioPath!).readAsBytesSync(), [0xFF, 0xFB, 0x90]);

    expect(requests.map((r) => r.url.path), [
      '/v1/speech-to-text',
      '/v1/text-to-speech/voice123',
    ]);
    for (final r in requests) {
      expect(r.headers['xi-api-key'], 'sk_test');
      expect(r.url.query.contains('sk_test'), isFalse);
    }
    final tts = requests.last as http.Request;
    expect(jsonDecode(tts.body), {
      'text': 'Quit the job.',
      'model_id': ElevenLabsClient.ttsModel,
    });
  });

  test('text: skips speech-to-text', () async {
    await pipeline(success).run('t');
    expect(requests.map((r) => r.url.path), ['/v1/text-to-speech/voice123']);
    expect((await repo.get('t'))!.voiceStatus, VoiceStatus.ready);
  });

  test('no key: offline, no network call', () async {
    await pipeline(success, secrets: const {}).run('v');
    expect((await repo.get('v'))!.voiceStatus, VoiceStatus.offline);
    expect(requests, isEmpty);
  });

  test('401: failed with a one-line reason', () async {
    await pipeline((r) async => http.Response('nope', 401)).run('v');
    final m = (await repo.get('v'))!;
    expect(m.voiceStatus, VoiceStatus.failed);
    expect(m.voiceError, 'ElevenLabs refused your key. Check it in Settings.');
  });

  test('402: out of free credits', () async {
    await pipeline((r) async => http.Response('', 402)).run('t');
    final m = (await repo.get('t'))!;
    expect(m.voiceStatus, VoiceStatus.failed);
    expect(
      m.voiceError,
      "Out of free credits this month. He'll use your voice.",
    );
  });

  test('timeout: failed, says it took too long', () async {
    await pipeline(
      (r) => Completer<http.Response>().future,
      timeout: const Duration(milliseconds: 10),
    ).run('t');
    final m = (await repo.get('t'))!;
    expect(m.voiceStatus, VoiceStatus.failed);
    expect(m.voiceError, 'ElevenLabs took too long to answer.');
  });

  test('offline: no signal', () async {
    await pipeline((r) async => throw const SocketException('no route'))
        .run('v');
    final m = (await repo.get('v'))!;
    expect(m.voiceStatus, VoiceStatus.offline);
    expect(m.tylerAudioPath, isNull);
  });

  test('resumePending retries rows left pending', () async {
    await pipeline(success).resumePending();
    expect((await repo.get('v'))!.voiceStatus, VoiceStatus.ready);
    expect((await repo.get('t'))!.voiceStatus, VoiceStatus.ready);
  });
}
