import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Failure reasons the pipeline turns into words on the slip.
sealed class VoiceFailure implements Exception {
  const VoiceFailure();
}

/// No network, DNS failure, connection reset.
class NoSignal extends VoiceFailure {
  const NoSignal();
}

/// ElevenLabs took too long.
class TimedOut extends VoiceFailure {
  const TimedOut();
}

/// ElevenLabs answered with an error status.
class HttpFailure extends VoiceFailure {
  const HttpFailure(this.statusCode, this.step);
  final int statusCode;

  /// "listen" (speech-to-text) or "speak" (text-to-speech).
  final String step;
}

/// The two ElevenLabs calls the app makes, and nothing else.
class ElevenLabsClient {
  ElevenLabsClient(
    this._http, {
    this.timeout = const Duration(seconds: 60),
    Uri? base,
  }) : _base = base ?? Uri.parse('https://api.elevenlabs.io');

  final http.Client _http;
  final Duration timeout;
  final Uri _base;

  /// Speech-to-text model (checked against the current ElevenLabs docs).
  static const sttModel = 'scribe_v2';

  /// Text-to-speech model available on the free plan.
  static const ttsModel = 'eleven_multilingual_v2';

  /// `POST /v1/speech-to-text`. Returns the transcript.
  Future<String> transcribe({
    required String apiKey,
    required Uint8List audio,
    required String filename,
  }) async {
    final request =
        http.MultipartRequest('POST', _base.resolve('/v1/speech-to-text'))
          ..headers['xi-api-key'] = apiKey
          ..fields['model_id'] = sttModel
          ..files.add(
            http.MultipartFile.fromBytes('file', audio, filename: filename),
          );
    final response = await _send(
      () async => http.Response.fromStream(await _http.send(request)),
    );
    if (response.statusCode != 200) {
      throw HttpFailure(response.statusCode, 'listen');
    }
    final json = jsonDecode(response.body) as Map<String, Object?>;
    return (json['text'] as String? ?? '').trim();
  }

  /// `POST /v1/text-to-speech/{voice_id}`. Returns mp3 bytes.
  Future<Uint8List> speak({
    required String apiKey,
    required String voiceId,
    required String text,
  }) async {
    final uri = _base.replace(
      path: '/v1/text-to-speech/${Uri.encodeComponent(voiceId)}',
      queryParameters: {'output_format': 'mp3_44100_128'},
    );
    final response = await _send(
      () => _http.post(
        uri,
        headers: {
          'xi-api-key': apiKey,
          'Content-Type': 'application/json',
          'Accept': 'audio/mpeg',
        },
        body: jsonEncode({'text': text, 'model_id': ttsModel}),
      ),
    );
    if (response.statusCode != 200) {
      throw HttpFailure(response.statusCode, 'speak');
    }
    return response.bodyBytes;
  }

  Future<http.Response> _send(Future<http.Response> Function() call) async {
    try {
      return await call().timeout(timeout);
    } on TimeoutException {
      throw const TimedOut();
    } on SocketException {
      throw const NoSignal();
    } on http.ClientException {
      throw const NoSignal();
    }
  }
}
