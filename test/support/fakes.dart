import 'dart:async';
import 'dart:io';

import 'package:tyler/core/audio/player.dart';
import 'package:tyler/features/delivery/data/notification_service.dart';
import 'package:tyler/features/messages/data/database.dart';
import 'package:tyler/features/record/data/recorder.dart';

class FakeNotificationService implements NotificationService {
  FakeNotificationService({this.exact = true, this.launchId});

  bool exact;
  String? launchId;
  final scheduled = <int, Message>{};
  final cancelled = <int>[];
  int notificationRequests = 0;
  int exactRequests = 0;

  @override
  Future<void> init({required void Function(String) onTap}) async {}

  @override
  Future<String?> launchMessageId() async => launchId;

  @override
  Future<bool> requestNotifications() async {
    notificationRequests++;
    return true;
  }

  @override
  Future<void> requestExact() async => exactRequests++;

  @override
  Future<bool> canScheduleExact() async => exact;

  @override
  Future<ScheduleKind> schedule(Message message) async {
    scheduled[message.notificationId!] = message;
    return exact ? ScheduleKind.exact : ScheduleKind.inexact;
  }

  @override
  Future<void> cancel(int notificationId) async {
    cancelled.add(notificationId);
    scheduled.remove(notificationId);
  }
}

class FakeRecorder implements Recorder {
  FakeRecorder({this.access = MicAccess.granted, this.failOnStop = false});

  MicAccess access;
  bool failOnStop;
  bool recording = false;
  String? path;
  int settingsOpened = 0;
  final _levels = StreamController<double>.broadcast();

  void emit(double level) => _levels.add(level);

  @override
  Future<MicAccess> micAccess({bool ask = true}) async => access;

  @override
  Future<void> openSettings() async => settingsOpened++;

  @override
  Future<void> start(String path) async {
    File(path).writeAsBytesSync([0, 1, 2]);
    recording = true;
    this.path = path;
  }

  @override
  Future<String?> stop() async {
    recording = false;
    if (failOnStop) throw StateError('mic lost');
    return path;
  }

  @override
  Stream<double> levels() => _levels.stream;

  @override
  Future<void> dispose() async => _levels.close();
}

class FakePlayer implements Player {
  final _states = StreamController<PlayerState>.broadcast();
  PlayerState _state = const PlayerState(duration: Duration(seconds: 42));
  String? loaded;
  double? pitch;

  @override
  Stream<PlayerState> get states => _states.stream;

  @override
  PlayerState get state => _state;

  void set(PlayerState state) {
    _state = state;
    _states.add(state);
  }

  @override
  Future<void> load(String path, {double pitch = 1}) async {
    loaded = path;
    this.pitch = pitch;
  }

  @override
  Future<void> play() async => set(
    PlayerState(
      playing: true,
      position: _state.position,
      duration: _state.duration,
    ),
  );

  @override
  Future<void> pause() async =>
      set(PlayerState(position: _state.position, duration: _state.duration));

  @override
  Future<void> dispose() async => _states.close();
}
