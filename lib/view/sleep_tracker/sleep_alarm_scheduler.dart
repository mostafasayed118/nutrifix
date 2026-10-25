import 'package:fitness_workout_app_1/core/utils/app_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../notification/local_notification_service.dart';
import 'models/sleep_alarm.dart';

class SleepAlarmPermissionException implements Exception {
  const SleepAlarmPermissionException();
}

class SleepAlarmScheduler {
  @visibleForTesting
  static Future<bool> Function() requestPermission =
      LocalNotificationService.requestPermission;

  static const int baseNotificationId = 20000;
  static const String channelId = 'sleep_alarms';

  static const NotificationDetails details = NotificationDetails(
    android: AndroidNotificationDetails(
      channelId,
      'Sleep alarms',
      channelDescription: 'Bedtime and wake up reminders',
      importance: Importance.max,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    ),
  );

  static int notificationId(
    SleepAlarm alarm,
    int dayIndex, {
    required bool wake,
  }) {
    return baseNotificationId + alarm.id * 20 + dayIndex * 2 + (wake ? 1 : 0);
  }

  static tz.TZDateTime nextForDay(
    tz.TZDateTime now,
    int weekday,
    int hour,
    int minute,
  ) {
    var occurrence = tz.TZDateTime(
      now.location,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    while (occurrence.weekday != weekday || !occurrence.isAfter(now)) {
      occurrence = tz.TZDateTime(
        now.location,
        occurrence.year,
        occurrence.month,
        occurrence.day + 1,
        hour,
        minute,
      );
    }
    return occurrence;
  }

  static Future<void> schedule(SleepAlarm alarm) async {
    LocalNotificationService.requireLocalTimeZone();
    if (!await requestPermission()) {
      throw const SleepAlarmPermissionException();
    }
    final now = tz.TZDateTime.now(tz.local);
    final scheduledIds = <int>[];
    try {
      for (final dayIndex in _dayIndexes(alarm)) {
        final weekday = dayIndex + 1;
        final bedId = notificationId(alarm, dayIndex, wake: false);
        final wakeId = notificationId(alarm, dayIndex, wake: true);
        await _scheduleOne(
          bedId,
          'Bedtime',
          'Bedtime at ${alarm.bedTimeLabel}',
          nextForDay(now, weekday, alarm.bedHour, alarm.bedMinute),
        );
        scheduledIds.add(bedId);
        await _scheduleOne(
          wakeId,
          'Wake up',
          'Wake up at ${alarm.wakeTimeLabel}',
          nextForDay(now, weekday, alarm.wakeHour, alarm.wakeMinute),
        );
        scheduledIds.add(wakeId);
      }
    } catch (_) {
      for (final id in scheduledIds) {
        try {
          await LocalNotificationService.flutterLocalNotificationsPlugin.cancel(
            id,
          );
        } catch (error) {
          AppLogger.error('SleepAlarmScheduler.schedule', error);
        }
      }
      rethrow;
    }
  }

  static Future<void> cancel(SleepAlarm alarm) async {
    for (final dayIndex in _dayIndexes(alarm)) {
      await LocalNotificationService.flutterLocalNotificationsPlugin.cancel(
        notificationId(alarm, dayIndex, wake: false),
      );
      await LocalNotificationService.flutterLocalNotificationsPlugin.cancel(
        notificationId(alarm, dayIndex, wake: true),
      );
    }
  }

  static Iterable<int> _dayIndexes(SleepAlarm alarm) sync* {
    for (var dayIndex = 0; dayIndex < 7; dayIndex++) {
      if (alarm.days.isEmpty || alarm.days.contains(dayIndex + 1)) {
        yield dayIndex;
      }
    }
  }

  static Future<void> _scheduleOne(
    int id,
    String title,
    String body,
    tz.TZDateTime when,
  ) {
    return LocalNotificationService.flutterLocalNotificationsPlugin
        .zonedSchedule(
      id,
      title,
      body,
      when,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }
}
