import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  /// INIT (IMPORTANT FIXED VERSION)
  static Future<void> init() async {
    tz.initializeTimeZones();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');

    const initSettings = InitializationSettings(
      android: androidInit,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        // Handle action buttons
        final payload = response.payload;

        if (payload == 'snooze') {
          // optional global handler
        }
      },
    );
  }

  // 🔔 ONE TIME NOTIFICATION
  static Future<void> scheduleTask({
    required String id,
    required String title,
    required DateTime time,
  }) async {
    await _plugin.zonedSchedule(
      id.hashCode,
      'Task Reminder',
      title,
      tz.TZDateTime.from(time, tz.local),
      _notificationDetails(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,

      // 🔥 ACTION BUTTONS
      payload: id,
    );
  }

  // 🔁 DAILY
  static Future<void> scheduleDaily({
    required String id,
    required String title,
    required TimeOfDay time,
  }) async {
    final now = tz.TZDateTime.now(tz.local);

    final scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    ).isBefore(now)
        ? tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day + 1,
      time.hour,
      time.minute,
    )
        : tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    await _plugin.zonedSchedule(
      id.hashCode,
      'Daily Task',
      title,
      scheduled,
      _notificationDetails(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
      payload: id,
    );
  }

  // ⏰ SNOOZE (10 min)
  static Future<void> snooze({
    required String id,
    required String title,
    int minutes = 10,
  }) async {
    final newTime = DateTime.now().add(Duration(minutes: minutes));

    await scheduleTask(
      id: id,
      title: title,
      time: newTime,
    );
  }

  // ❌ CANCEL
  static Future<void> cancel(String id) async {
    await _plugin.cancel(id.hashCode);
  }

  // 🎯 NOTIFICATION UI + ACTION BUTTONS
  static NotificationDetails _notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'task_channel',
        'Task Notifications',
        channelDescription: 'Task reminders',
        importance: Importance.max,
        priority: Priority.high,
        actions: <AndroidNotificationAction>[
          AndroidNotificationAction(
            'done',
            'Done',
            showsUserInterface: true,
          ),
          AndroidNotificationAction(
            'snooze',
            'Snooze 10m',
            showsUserInterface: false,
          ),
        ],
      ),
    );
  }
}