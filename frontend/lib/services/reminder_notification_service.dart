import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../models/plant_reminder.dart';

class ReminderNotificationService {
  ReminderNotificationService._();

  static final ReminderNotificationService instance =
      ReminderNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<bool> hasNotificationPermission() async {
    if (kIsWeb) return false;
    try {
      final status = await Permission.notification.status;
      return status.isGranted;
    } catch (_) {
      return false;
    }
  }

  Future<bool> ensurePermission() async {
    if (kIsWeb) return false;
    try {
      final status = await Permission.notification.status;
      if (status.isGranted) return true;
      final result = await Permission.notification.request();
      return result.isGranted;
    } catch (_) {
      return false;
    }
  }

  Future<void> initialize() async {
    if (kIsWeb || _initialized) return;
    try {
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const settings = InitializationSettings(android: androidSettings);
      await _plugin.initialize(settings);
      _initialized = true;
    } catch (_) {}
  }

  Future<bool> scheduleReminder({
    required PlantReminder reminder,
    required String plantName,
    required String diseaseName,
  }) async {
    if (kIsWeb) return false;
    try {
      try {
        tzdata.initializeTimeZones();
      } catch (_) {}
      await initialize();
      if (!_initialized) return false;
      final scheduled = tz.TZDateTime.from(reminder.dueDate, tz.local);
      if (scheduled.isBefore(tz.TZDateTime.now(tz.local))) return false;
      const androidDetails = AndroidNotificationDetails(
        'treatment_reminders',
        'Treatment Reminders',
        channelDescription: 'Reminders to treat your tomato plants',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      );
      const details = NotificationDetails(android: androidDetails);
      await _plugin.zonedSchedule(
        reminder.notificationId,
        'Treatment reminder: $plantName',
        'Time to check $plantName ($diseaseName).',
        scheduled,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> cancelReminder(int notificationId) async {
    if (kIsWeb) return;
    try {
      await _plugin.cancel(notificationId);
    } catch (_) {}
  }
}
