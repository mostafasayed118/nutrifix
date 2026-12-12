import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/notification/local_notification_service.dart';
import 'package:nutrifix/view/sleep_tracker/models/sleep_alarm.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_alarm_store.dart';
import 'package:timezone/timezone.dart' as tz;

class SleepAlarmPermissionException implements Exception {
  const SleepAlarmPermissionException();
}

class SleepAlarmScheduler {
  @visibleForTesting
  static Future<bool> Function() requestPermission =
      LocalNotificationService.requestPermission;

  /// Test seams replacing the platform schedule/cancel calls.
  @visibleForTesting
  static Future<void> Function(SleepAlarm alarm)? scheduleOverride;

  @visibleForTesting
  static Future<void> Function(SleepAlarm alarm)? cancelOverride;

  @visibleForTesting
  static void resetForTest() {
    scheduleOverride = null;
    cancelOverride = null;
    requestPermission = LocalNotificationService.requestPermission;
  }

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

  /// The notification presentation for one alarm, honouring its vibrate
  /// choice (the shared [details] above vibrate by platform default).
  static NotificationDetails detailsFor(SleepAlarm alarm) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        'Sleep alarms',
        channelDescription: 'Bedtime and wake up reminders',
        importance: Importance.max,
        priority: Priority.high,
        enableVibration: alarm.vibrate,
        vibrationPattern: alarm.vibrate
            ? Int64List.fromList(const <int>[0, 500, 250, 500])
            : null,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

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

  static Future<void> schedule(SleepAlarm alarm,
      [AppLocalizations? l10n]) async {
    final override = scheduleOverride;
    if (override != null) {
      return override(alarm);
    }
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
          l10n?.bedtime ?? 'Bedtime',
          l10n?.sleepBedtimeAt(alarm.bedTimeLabel) ??
              'Bedtime at ${alarm.bedTimeLabel}',
          nextForDay(now, weekday, alarm.bedHour, alarm.bedMinute),
          alarm,
          kind: 'sleep_bedtime',
        );
        scheduledIds.add(bedId);
        await _scheduleOne(
          wakeId,
          l10n?.wakeUp ?? 'Wake up',
          l10n?.sleepWakeUpAt(alarm.wakeTimeLabel) ??
              'Wake up at ${alarm.wakeTimeLabel}',
          nextForDay(now, weekday, alarm.wakeHour, alarm.wakeMinute),
          alarm,
          kind: 'sleep_wake',
        );
        scheduledIds.add(wakeId);
      }
    } catch (_) {
      for (final id in scheduledIds) {
        try {
          await LocalNotificationService.flutterLocalNotificationsPlugin
              .cancel(id: id);
        } catch (error) {
          AppLogger.error('SleepAlarmScheduler.schedule', error);
        }
      }
      rethrow;
    }
  }

  static Future<void> cancel(SleepAlarm alarm) async {
    final override = cancelOverride;
    if (override != null) {
      return override(alarm);
    }
    for (final dayIndex in _dayIndexes(alarm)) {
      for (final wake in const <bool>[false, true]) {
        try {
          await LocalNotificationService.flutterLocalNotificationsPlugin
              .cancel(id: notificationId(alarm, dayIndex, wake: wake));
        } catch (error) {
          AppLogger.error('SleepAlarmScheduler.cancel', error);
        }
      }
    }
  }

  static Iterable<int> _dayIndexes(SleepAlarm alarm) sync* {
    for (var dayIndex = 0; dayIndex < 7; dayIndex++) {
      if (alarm.days.isEmpty || alarm.days.contains(dayIndex + 1)) {
        yield dayIndex;
      }
    }
  }

  /// Re-schedules every enabled alarm, e.g. at app start after a timezone
  /// change. A failure for one alarm is logged and does not stop the rest.
  static Future<void> rescheduleEnabled() async {
    await SleepAlarmStore.instance.load();
    for (final alarm in SleepAlarmStore.instance.alarms) {
      if (!alarm.enabled) {
        continue;
      }
      try {
        await schedule(alarm);
      } catch (error) {
        AppLogger.error('SleepAlarmScheduler.rescheduleEnabled', error);
      }
    }
  }

  static Future<void> _scheduleOne(
    int id,
    String title,
    String body,
    tz.TZDateTime when,
    SleepAlarm alarm, {
    required String kind,
  }) {
    return LocalNotificationService.flutterLocalNotificationsPlugin
        .zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: when,
      notificationDetails: detailsFor(alarm),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      // Carries the tap-time history metadata back to Dart; see
      // NotificationHistoryStore.entryForTap.
      payload: jsonEncode({
        'kind': kind,
        'title': title,
        'body': body,
        'scheduledFor': when.toIso8601String(),
      }),
    );
  }
}
