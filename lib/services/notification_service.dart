import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/habit.dart';

/// One reminder per habit, on the days it is planned for.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  /// Called when the user taps the notification. Set by the app.
  VoidCallback? onTap;

  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
    } catch (_) {
      // keep UTC fallback
    }
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: (_) => onTap?.call(),
    );
    _ready = true;
  }

  /// True when the app was cold-started by tapping the reminder.
  Future<bool> launchedFromNotification() async {
    try {
      await init();
      final details = await _plugin.getNotificationAppLaunchDetails();
      return details?.didNotificationLaunchApp ?? false;
    } catch (e) {
      debugPrint('Launch details failed: $e');
      return false;
    }
  }

  Future<bool> requestPermission() async {
    await init();
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ok = await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      return ok ?? false;
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      final impl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final ok = await impl?.requestNotificationsPermission();
      return ok ?? true;
    }
    return true;
  }

  /// Replaces all scheduled reminders with those of [habits]. A habit with
  /// fixed weekdays reminds on those days, a weekly or monthly goal every day.
  Future<void> syncHabits(List<Habit> habits) async {
    try {
      await init();
      await _plugin.cancelAll();
      const details = NotificationDetails(
        android: AndroidNotificationDetails('pixi_habits', 'Habits',
            channelDescription: 'Reminders for your habits',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority),
        iOS: DarwinNotificationDetails(),
      );
      final now = tz.TZDateTime.now(tz.local);
      var slot = 0, used = 0;
      for (final h in habits) {
        final base = slot++ * 10;
        if (!h.reminder) continue;
        final days = h.period == GoalPeriod.day ? h.days : const [1, 2, 3, 4, 5, 6, 7];
        // every day needs one repeating notification, single weekdays one each
        final daily = days.length == 7;
        for (final wd in daily ? const [0] : days) {
          if (++used > 60) return; // iOS keeps at most 64 pending notifications
          var when = tz.TZDateTime(tz.local, now.year, now.month, now.day, h.remHour, h.remMinute);
          while ((!daily && when.weekday != wd) || !when.isAfter(now)) {
            when = when.add(const Duration(days: 1));
          }
          await _plugin.zonedSchedule(
            base + wd,
            h.name,
            h.note.isEmpty ? null : h.note,
            when,
            details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
            matchDateTimeComponents: daily ? DateTimeComponents.time : DateTimeComponents.dayOfWeekAndTime,
          );
        }
      }
    } catch (e) {
      debugPrint('Scheduling reminders failed: $e');
    }
  }
}
