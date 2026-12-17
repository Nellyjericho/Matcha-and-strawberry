import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    final timezone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezone.identifier));
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  Future<bool> requestPermissions() async {
    await initialize();
    if (defaultTargetPlatform != TargetPlatform.android) return false;

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final enabled = await android?.areNotificationsEnabled();
    if (enabled == true) return true;

    final granted = await android?.requestNotificationsPermission() ?? false;
    if (!granted) {
      debugPrint(
        'Task reminders are disabled. Allow notifications in Android app settings.',
      );
    }
    return granted;
  }

  Future<void> scheduleTaskReminder({
    required String taskId,
    required String title,
    required DateTime scheduledStart,
  }) async {
    if (!_initialized) {
      debugPrint(
        'Task reminder skipped because notifications are not initialized.',
      );
      return;
    }
    if (defaultTargetPlatform != TargetPlatform.android) return;

    final start = scheduledStart.toLocal();
    final now = DateTime.now();
    if (!start.isAfter(now)) {
      await cancelTaskReminder(taskId);
      return;
    }

    final tenMinutesBefore = start.subtract(const Duration(minutes: 10));
    final reminderAt = tenMinutesBefore.isAfter(now) ? tenMinutesBefore : start;
    final body = reminderAt == start
        ? '$title is starting now'
        : '$title starts in 10 minutes';

    await _plugin.zonedSchedule(
      id: _notificationId(taskId),
      title: 'Gentle reminder',
      body: body,
      scheduledDate: tz.TZDateTime.from(reminderAt, tz.local),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'task_reminders',
          'Task reminders',
          channelDescription: 'Gentle reminders before scheduled tasks',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancelTaskReminder(String taskId) async {
    if (!_initialized || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    await _plugin.cancel(id: _notificationId(taskId));
  }

  Future<void> showTestNotification() async {
    if (!_initialized) {
      throw StateError('Initialize notifications before sending a test.');
    }
    if (defaultTargetPlatform != TargetPlatform.android) {
      throw UnsupportedError('Test notifications are currently Android-only.');
    }

    await _plugin.show(
      id: 9002,
      title: 'Notifications are working',
      body: 'Your Matcha & Strawberry task reminders are ready.',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'task_reminders',
          'Task reminders',
          channelDescription: 'Gentle reminders before scheduled tasks',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }

  Future<void> showHydrationReminder() async {
    if (!_initialized || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    await _plugin.show(
      id: 9001,
      title: 'Hydration pause',
      body: 'One gentle cup of water?',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'wellness_reminders',
          'Wellness reminders',
          channelDescription: 'Gentle wellness check-ins',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
    );
  }

  int _notificationId(String taskId) {
    var hash = 0x811c9dc5;
    for (final unit in taskId.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0x7fffffff;
    }
    return hash == 0 ? 1 : hash;
  }
}

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(),
);
