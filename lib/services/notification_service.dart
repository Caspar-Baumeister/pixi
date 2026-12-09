import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../core/reminders.dart';
import '../models/habit.dart';

/// The reminders of the habits and the daily check-in.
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

  /// What this run of the app has scheduled, by id. null until the first
  /// sync, which starts from a clean slate.
  Map<int, PlannedNotification>? _scheduled;
  AppData? _next;
  bool _running = false;

  /// Tests and the desktop have no notifications.
  bool get _available => !kIsWeb && (Platform.isIOS || Platform.isAndroid);

  /// Brings the waiting notifications in line with [data]: the reminders of
  /// the habits and the daily check-in, as single notifications for the next
  /// days (core/reminders.dart, reminderPlan). Call it after every change,
  /// on start and on every return: it only touches what differs.
  ///
  /// Calls that come in while one is running are folded into one run with
  /// the newest data.
  Future<void> sync(AppData data) async {
    if (!_available) return;
    _next = data;
    if (_running) return;
    _running = true;
    try {
      while (_next != null) {
        final d = _next!;
        _next = null;
        await _apply(d);
      }
    } finally {
      _running = false;
    }
  }

  Future<void> _apply(AppData data) async {
    try {
      await init();
      const details = NotificationDetails(
        android: AndroidNotificationDetails('pixi_habits', 'Habits',
            channelDescription: 'Reminders for your habits',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority),
        iOS: DarwinNotificationDetails(),
      );
      final now = DateTime.now();
      final lang = PlatformDispatcher.instance.locale.languageCode == 'de' ? 'de' : 'en';
      final plan = reminderPlan(data, now: now, lang: lang);
      final want = {for (final p in plan) p.id: p};
      if (_scheduled == null) {
        await _plugin.cancelAll();
        _scheduled = {};
      }
      final have = _scheduled!;
      for (final old in have.values.toList()) {
        if (want[old.id]?.signature == old.signature) continue;
        // one that has already been shown stays in the notification centre
        if (old.when.isAfter(now)) await _plugin.cancel(old.id);
        have.remove(old.id);
      }
      for (final p in plan) {
        if (have.containsKey(p.id)) continue;
        final w = p.when;
        await _plugin.zonedSchedule(
          p.id,
          p.title,
          p.body,
          tz.TZDateTime(tz.local, w.year, w.month, w.day, w.hour, w.minute),
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        );
        have[p.id] = p;
      }
    } catch (e) {
      debugPrint('Scheduling reminders failed: $e');
      _scheduled = null; // start from a clean slate next time
    }
  }
}
