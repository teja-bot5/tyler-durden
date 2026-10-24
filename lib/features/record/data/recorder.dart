import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

/// Microphone permission as the record screen sees it.
enum MicAccess { granted, denied, blocked }

/// What the record screen needs from the microphone.
abstract interface class Recorder {
  Future<MicAccess> micAccess({bool ask = true});

  /// Opens the system settings page for the app.
  Future<void> openSettings();

  Future<void> start(String path);

  /// Stops and returns the file path, or null if nothing was written.
  Future<String?> stop();

  /// Input level, 0 (silence) to 1 (loud), roughly 20 times a second.
  Stream<double> levels();

  Future<void> dispose();
}

/// The `record` package: AAC-LC `.m4a`, 44.1 kHz mono.
class DeviceRecorder implements Recorder {
  final _recorder = AudioRecorder();

  @override
  Future<MicAccess> micAccess({bool ask = true}) async {
    var status = await Permission.microphone.status;
    if (!status.isGranted && ask && !status.isPermanentlyDenied) {
      status = await Permission.microphone.request();
    }
    if (status.isGranted) return MicAccess.granted;
    return status.isPermanentlyDenied ? MicAccess.blocked : MicAccess.denied;
  }

  @override
  Future<void> openSettings() => openAppSettings();

  @override
  Future<void> start(String path) {
    return _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        sampleRate: 44100,
        numChannels: 1,
        bitRate: 96000,
      ),
      path: path,
    );
  }

  @override
  Future<String?> stop() => _recorder.stop();

  @override
  Stream<double> levels() {
    return _recorder
        .onAmplitudeChanged(const Duration(milliseconds: 50))
        .map((a) => ((a.current + 50) / 50).clamp(0.0, 1.0));
  }

  @override
  Future<void> dispose() => _recorder.dispose();
}
