import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    hide Message;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../messages/data/database.dart';
import '../domain/notification_body.dart';

/// How a notification ended up scheduled.
enum ScheduleKind { exact, inexact }

/// Everything the app asks of the notification system.
abstract interface class NotificationService {
  Future<void> init({required void Function(String messageId) onTap});

  /// The message id when the app was cold-started from a notification.
  Future<String?> launchMessageId();

  /// Asks to show notifications (Android 13+). Returns whether allowed.
  Future<bool> requestNotifications();

  /// Sends you to the system page for exact alarms.
  Future<void> requestExact();

  Future<bool> canScheduleExact();

  Future<ScheduleKind> schedule(Message message);

  Future<void> cancel(int notificationId);
}

/// The real thing, backed by flutter_local_notifications.
class LocalNotificationService implements NotificationService {
  LocalNotificationService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  static const _channel = AndroidNotificationChannel(
    'tyler',
    'Tyler',
    description: 'When he brings something back.',
    importance: Importance.high,
  );

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> init({required void Function(String messageId) onTap}) async {
    tzdata.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } on Object {
      // Unknown zone name: fall back to UTC offsets via DateTime.
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_stat_tyler'),
      ),
      onDidReceiveNotificationResponse: (response) {
        final id = response.payload;
        if (id != null && id.isNotEmpty) onTap(id);
      },
    );
    await _android?.createNotificationChannel(_channel);
  }

  @override
  Future<String?> launchMessageId() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    final id = details.notificationResponse?.payload;
    return (id == null || id.isEmpty) ? null : id;
  }

  @override
  Future<bool> requestNotifications() async {
    return await _android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> requestExact() async {
    await _android?.requestExactAlarmsPermission();
  }

  @override
  Future<bool> canScheduleExact() async {
    return await _android?.canScheduleExactNotifications() ?? false;
  }

  @override
  Future<ScheduleKind> schedule(Message message) async {
    final at = message.deliverAt;
    final id = message.notificationId;
    if (at == null || id == null) {
      throw ArgumentError('Message ${message.id} has nowhere to go.');
    }
    final exact = await canScheduleExact();
    await _plugin.zonedSchedule(
      id: id,
      title: notificationTitle,
      body: notificationBody(message),
      scheduledDate: tz.TZDateTime.from(at, tz.local),
      payload: message.id,
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
        ),
      ),
    );
    return exact ? ScheduleKind.exact : ScheduleKind.inexact;
  }

  @override
  Future<void> cancel(int notificationId) => _plugin.cancel(id: notificationId);
}
