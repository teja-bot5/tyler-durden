import 'dart:io';

import 'package:drift/drift.dart' show Value;

import '../../messages/data/message_repository.dart';
import '../../settings/data/settings_repository.dart';
import '../data/elevenlabs_client.dart';

/// Pitch for "your voice, made rough" when he has no voice of his own.
const offlinePitch = 0.82;

/// Turns a kept message into Tyler's voice (SPEC.md → voice pipeline).
class VoicePipeline {
  VoicePipeline({
    required this._messages,
    required this._settings,
    required this._client,
    required this._audioDir,
  });

  final MessageRepository _messages;
  final SettingsRepository _settings;
  final ElevenLabsClient _client;
  final Future<Directory> Function() _audioDir;
  final _running = <String>{};

  /// Makes his voice for one message. Never throws: the outcome is written
  /// to the row as a status the slip can put into words.
  Future<void> run(String id) async {
    if (!_running.add(id)) return;
    try {
      await _run(id);
    } finally {
      _running.remove(id);
    }
  }

  /// Retries rows left `pending` by a previous run of the app.
  Future<void> resumePending() async {
    for (final message in await _messages.pendingVoice()) {
      await run(message.id);
    }
  }

  Future<void> _run(String id) async {
    final message = await _messages.get(id);
    if (message == null) return;

    final apiKey = await _settings.apiKey();
    final voiceId = await _settings.voiceId();
    if (apiKey == null ||
        apiKey.isEmpty ||
        voiceId == null ||
        voiceId.isEmpty) {
      return _set(id, VoiceStatus.offline);
    }

    await _set(id, VoiceStatus.pending);
    try {
      var text = message.body;
      if (message.kind == MessageKind.voice) {
        final path = message.originalAudioPath;
        if (path == null) {
          await _set(id, VoiceStatus.failed, 'Your recording is missing.');
          return;
        }
        text = await _client.transcribe(
          apiKey: apiKey,
          audio: await File(path).readAsBytes(),
          filename: path.split(Platform.pathSeparator).last,
        );
        await _messages.update(id, MessagesCompanion(body: Value(text)));
      }
      if (text == null || text.trim().isEmpty) {
        await _set(id, VoiceStatus.failed, 'ElevenLabs heard no words in it.');
        return;
      }
      final mp3 = await _client.speak(
        apiKey: apiKey,
        voiceId: voiceId,
        text: text,
      );
      final dir = await _audioDir();
      final file = File('${dir.path}${Platform.pathSeparator}$id.tyler.mp3');
      await file.writeAsBytes(mp3, flush: true);
      await _messages.update(
        id,
        MessagesCompanion(
          tylerAudioPath: Value(file.path),
          voiceStatus: const Value(VoiceStatus.ready),
          voiceError: const Value(null),
        ),
      );
    } on NoSignal {
      await _set(id, VoiceStatus.offline);
    } on TimedOut {
      await _set(id, VoiceStatus.failed, 'ElevenLabs took too long to answer.');
    } on HttpFailure catch (e) {
      await _set(id, VoiceStatus.failed, voiceErrorFor(e));
    } on FileSystemException {
      await _set(
        id,
        VoiceStatus.failed,
        "His voice couldn't be saved on the phone.",
      );
    } on FormatException {
      await _set(
        id,
        VoiceStatus.failed,
        'ElevenLabs sent back something unreadable.',
      );
    }
  }

  Future<void> _set(String id, VoiceStatus status, [String? error]) {
    return _messages.update(
      id,
      MessagesCompanion(voiceStatus: Value(status), voiceError: Value(error)),
    );
  }
}

/// One line of what failed, in your voice.
String voiceErrorFor(HttpFailure e) {
  return switch (e.statusCode) {
    401 || 403 => 'ElevenLabs refused your key. Check it in Settings.',
    402 => "Out of free credits this month. He'll use your voice.",
    404 when e.step == 'speak' => "ElevenLabs can't find that voice ID.",
    400 || 422 => "ElevenLabs couldn't use this one.",
    429 => 'ElevenLabs is busy. Wait a minute.',
    _ => 'ElevenLabs failed with error ${e.statusCode}.',
  };
}
