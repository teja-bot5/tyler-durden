import 'dart:async';

import 'package:just_audio/just_audio.dart' as ja;

/// Playback snapshot.
class PlayerState {
  const PlayerState({
    this.playing = false,
    this.completed = false,
    this.position = Duration.zero,
    this.duration,
  });

  final bool playing;
  final bool completed;
  final Duration position;
  final Duration? duration;

  double get progress {
    final total = duration?.inMilliseconds ?? 0;
    if (completed) return 1;
    if (total <= 0) return 0;
    return (position.inMilliseconds / total).clamp(0, 1);
  }
}

/// What the screens need from an audio player.
abstract interface class Player {
  Stream<PlayerState> get states;
  PlayerState get state;

  /// Loads a file. [pitch] below 1 makes it rough (his voice, offline).
  Future<void> load(String path, {double pitch = 1});
  Future<void> play();
  Future<void> pause();
  Future<void> dispose();
}

/// just_audio-backed player.
class JustAudioPlayer implements Player {
  JustAudioPlayer() {
    _subs.add(_player.playerStateStream.listen((_) => _emit()));
    _subs.add(_player.positionStream.listen((_) => _emit()));
    _subs.add(_player.durationStream.listen((_) => _emit()));
  }

  final _player = ja.AudioPlayer();
  final _controller = StreamController<PlayerState>.broadcast();
  final _subs = <StreamSubscription<Object?>>[];
  PlayerState _state = const PlayerState();

  @override
  Stream<PlayerState> get states => _controller.stream;

  @override
  PlayerState get state => _state;

  void _emit() {
    final completed = _player.processingState == ja.ProcessingState.completed;
    _state = PlayerState(
      playing: _player.playing && !completed,
      completed: completed,
      position: _player.position,
      duration: _player.duration,
    );
    _controller.add(_state);
  }

  @override
  Future<void> load(String path, {double pitch = 1}) async {
    await _player.setFilePath(path);
    await _player.setPitch(pitch);
  }

  @override
  Future<void> play() async {
    if (_player.processingState == ja.ProcessingState.completed) {
      await _player.seek(Duration.zero);
    }
    unawaited(_player.play());
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> dispose() async {
    for (final s in _subs) {
      await s.cancel();
    }
    await _controller.close();
    await _player.dispose();
  }
}
