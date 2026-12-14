import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../core/time_format.dart';
import '../models/sleep_schedule.dart';

/// Schedules weekly bedtime and wake-up reminders and asks for the Android
/// permissions they need (notifications on 13+, exact alarms on 12+).
class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  static const _channelId = 'sleep_schedule';
  static const _timezoneChannel = MethodChannel('night_mode_scheduler/timezone');

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _askedExactAlarm = false;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  Future<void> init() async {
    tzdata.initializeTimeZones();
    try {
      final name = await _timezoneChannel.invokeMethod<String>('getLocalTimezone');
      tz.setLocalLocation(tz.getLocation(name!));
    } catch (e) {
      debugPrint('Falling back to UTC, timezone lookup failed: $e');
    }
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_stat_moon'),
      ),
    );
  }

  /// Asks for notification permission (and, once per launch, exact alarms).
  /// Returns whether notifications are allowed.
  Future<bool> requestPermissions() async {
    final android = _android;
    if (android == null) return false;

    final granted = await android.requestNotificationsPermission() ?? false;
    if (granted &&
        !_askedExactAlarm &&
        !(await android.canScheduleExactNotifications() ?? true)) {
      _askedExactAlarm = true;
      await android.requestExactAlarmsPermission();
    }
    return granted;
  }

  /// Replaces every pending reminder with the ones for [schedules].
  Future<void> sync(List<SleepSchedule> schedules) async {
    await _plugin.cancelAll();

    final android = _android;
    if (android == null) return;
    if (!(await android.areNotificationsEnabled() ?? false)) return;

    final exact = await android.canScheduleExactNotifications() ?? false;
    final mode = exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    for (final s in schedules.where((s) => s.enabled)) {
      // The wake-up happens the next morning when it is earlier than bedtime.
      final wakesNextDay = s.wakeUp.totalMinutes <= s.bedtime.totalMinutes;
      for (final day in s.days) {
        await _scheduleWeekly(
          id: s.id * 100 + day * 10,
          weekday: day,
          time: s.bedtime,
          title: 'Time for bed 🌙',
          body: 'Wind down now. Your alarm is set for ${s.wakeUp.label}.',
          mode: mode,
        );
        await _scheduleWeekly(
          id: s.id * 100 + day * 10 + 1,
          weekday: wakesNextDay ? day % 7 + 1 : day,
          time: s.wakeUp,
          title: 'Good morning ☀️',
          body: 'Time to wake up (${s.wakeUp.label}).',
          mode: mode,
        );
      }
    }
  }

  Future<void> _scheduleWeekly({
    required int id,
    required int weekday,
    required TimeOfDay time,
    required String title,
    required String body,
    required AndroidScheduleMode mode,
  }) {
    return _plugin.zonedSchedule(
      id,
      title,
      body,
      _nextOccurrence(weekday, time),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          'Sleep schedule',
          channelDescription: 'Bedtime and wake-up reminders',
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
        ),
      ),
      androidScheduleMode: mode,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  /// Next date (strictly in the future) that falls on [weekday] at [time].
  tz.TZDateTime _nextOccurrence(int weekday, TimeOfDay time) {
    final now = tz.TZDateTime.now(tz.local);
    var date = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, time.hour, time.minute);
    while (date.weekday != weekday || !date.isAfter(now)) {
      // Rebuild from the calendar date so daylight-saving shifts keep the hour.
      date = tz.TZDateTime(
          tz.local, date.year, date.month, date.day + 1, time.hour, time.minute);
    }
    return date;
  }
}
