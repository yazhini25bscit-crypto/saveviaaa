import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

abstract class SaveviaNotificationBackend {
  Future<void> initialize();
  Future<bool> requestPermission();
  Future<bool> areNotificationsEnabled();
  Future<void> showInstant({
    required int id,
    required String title,
    required String body,
    String? payload,
  });
  Future<void> scheduleDaily({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
  });
  Future<void> scheduleOneShot({
    required int id,
    required DateTime scheduledAt,
    required String title,
    required String body,
  });
  Future<void> cancel(int id);
  Future<void> cancelAll();
}

class LocalNotificationBackend implements SaveviaNotificationBackend {
  static const String _channelId = 'savevia_reminders';
  static const String _channelName = 'Savevia Scheme Reminders';
  static const String _channelDesc =
      'Daily scheme reminders, saved scheme updates, pending documents, and verified deadlines.';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  NotificationDetails get _details => const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.high,
          priority: Priority.high,
        ),
      );

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    try {
      tz_data.initializeTimeZones();
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidSettings);
      await _plugin.initialize(settings: initSettings);
      _initialized = true;
    } catch (_) {
      // Safe no-op on unsupported desktop/test environments
    }
  }

  @override
  Future<bool> requestPermission() async {
    await initialize();
    if (kIsWeb) return false;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission();
      return granted ?? true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> areNotificationsEnabled() async {
    await initialize();
    if (kIsWeb) return false;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return await android?.areNotificationsEnabled() ?? true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> showInstant({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    await initialize();
    if (!_initialized || kIsWeb) return;
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: _details,
        payload: payload,
      );
    } catch (_) {}
  }

  @override
  Future<void> scheduleDaily({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    await initialize();
    if (!_initialized || kIsWeb) return;
    try {
      final now = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduled,
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {}
  }

  @override
  Future<void> scheduleOneShot({
    required int id,
    required DateTime scheduledAt,
    required String title,
    required String body,
  }) async {
    await initialize();
    if (!_initialized || kIsWeb) return;
    try {
      final tzTime = tz.TZDateTime.from(scheduledAt, tz.local);
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tzTime,
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (_) {}
  }

  @override
  Future<void> cancel(int id) async {
    if (!_initialized || kIsWeb) return;
    try {
      await _plugin.cancel(id: id);
    } catch (_) {}
  }

  @override
  Future<void> cancelAll() async {
    if (!_initialized || kIsWeb) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}

class InMemoryNotificationBackend implements SaveviaNotificationBackend {
  bool initialized = false;
  bool permissionResult;
  final List<({int id, String title, String body, String? payload})> shown = [];
  final List<({int id, int hour, int minute, String title, String body})>
      dailySchedules = [];
  final List<({int id, DateTime scheduledAt, String title, String body})>
      oneShotSchedules = [];
  final List<int> cancelledIds = [];
  bool cancelledAll = false;

  InMemoryNotificationBackend({this.permissionResult = true});

  @override
  Future<void> initialize() async {
    initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    initialized = true;
    return permissionResult;
  }

  @override
  Future<bool> areNotificationsEnabled() async => permissionResult;

  @override
  Future<void> showInstant({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    shown.add((id: id, title: title, body: body, payload: payload));
  }

  @override
  Future<void> scheduleDaily({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    dailySchedules.add((
      id: id,
      hour: hour,
      minute: minute,
      title: title,
      body: body,
    ));
  }

  @override
  Future<void> scheduleOneShot({
    required int id,
    required DateTime scheduledAt,
    required String title,
    required String body,
  }) async {
    oneShotSchedules.add((
      id: id,
      scheduledAt: scheduledAt,
      title: title,
      body: body,
    ));
  }

  @override
  Future<void> cancel(int id) async {
    cancelledIds.add(id);
  }

  @override
  Future<void> cancelAll() async {
    cancelledAll = true;
    dailySchedules.clear();
    oneShotSchedules.clear();
  }
}
