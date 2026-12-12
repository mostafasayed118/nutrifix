import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:nutrifix/core/models/medicine.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/notification/local_notification_service.dart';
import 'package:nutrifix/view/reminder/medicine_type_labels.dart';
import 'package:timezone/timezone.dart' as tz;

/// Schedules medicine reminders with exact delivery.
///
/// Only the medicine flow uses this scheduler; sleep alarms keep their own
/// inexact scheduler and are never touched here.
class MedicineReminderScheduler {
  static const AndroidScheduleMode scheduleMode =
      AndroidScheduleMode.exactAllowWhileIdle;

  @visibleForTesting
  static Future<bool> Function() canScheduleExact = _canScheduleExact;

  @visibleForTesting
  static Future<bool> Function() requestExactAlarms = _requestExactAlarms;

  @visibleForTesting
  static Future<void> Function({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required AndroidNotificationDetails details,
    required AndroidScheduleMode mode,
  }) scheduleAlarm = _scheduleAlarm;

  @visibleForTesting
  static Future<void> Function(int id) cancelAlarm = _cancelAlarm;

  static AndroidFlutterLocalNotificationsPlugin? get _android =>
      LocalNotificationService.flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

  static Future<bool> _canScheduleExact() async =>
      await _android?.canScheduleExactNotifications() ?? true;

  static Future<bool> _requestExactAlarms() async =>
      await _android?.requestExactAlarmsPermission() ?? true;

  static Future<void> _cancelAlarm(int id) =>
      LocalNotificationService.flutterLocalNotificationsPlugin.cancel(id: id);

  static Future<void> _scheduleAlarm({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required AndroidNotificationDetails details,
    required AndroidScheduleMode mode,
  }) {
    return LocalNotificationService.flutterLocalNotificationsPlugin
        .zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: NotificationDetails(
        android: details,
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: mode,
      matchDateTimeComponents: DateTimeComponents.time,
      // Carries the tap-time history metadata back to Dart; see
      // NotificationHistoryStore.entryForTap.
      payload: jsonEncode({
        'kind': 'medicine',
        'title': title,
        'body': body,
        'scheduledFor': scheduledDate.toIso8601String(),
      }),
    );
  }

  /// Checks, requests and rechecks the exact-alarm permission.
  ///
  /// The caller may only save and schedule after this returns `true`.
  static Future<bool> ensureExactPermission() async {
    if (await canScheduleExact()) {
      return true;
    }
    await requestExactAlarms();
    return canScheduleExact();
  }

  /// The channel is byte-for-byte the existing medicine channel.
  static AndroidNotificationDetails _details() => AndroidNotificationDetails(
        'repeatDailyAtTime channel id',
        'repeatDailyAtTime channel name',
        importance: Importance.max,
        ledColor: AppColorTheme.light.teal, // teal is identical in both themes
        ledOffMs: 1000,
        ledOnMs: 1000,
        enableLights: true,
      );

  static Future<void> scheduleMedicine(
    Medicine medicine,
    AppLocalizations l10n,
  ) async {
    LocalNotificationService.requireLocalTimeZone();
    final startTime = medicine.startTime;
    if (startTime == null ||
        startTime.length != 4 ||
        int.tryParse(startTime) == null) {
      throw StateError('Invalid start time');
    }

    final startHour = int.parse(startTime.substring(0, 2));
    final minute = int.parse(startTime.substring(2, 4));
    final interval = medicine.interval ?? 0;
    final ids = medicine.notificationIDs ?? const <dynamic>[];
    final count = interval > 0 ? (24 / interval).floor() : 0;
    final details = _details();

    final scheduledIds = <int>[];
    try {
      for (var i = 0; i < count; i++) {
        final hour = (startHour + interval * i) % 24;
        final id = int.parse(ids[i].toString());
        await scheduleAlarm(
          id: id,
          title: l10n.reminderNotificationTitle(
            medicine.medicineName ?? '',
          ),
          body: medicine.medicineType != null && medicine.medicineType != 'None'
              ? l10n.reminderNotificationBodyWithType(
                  medicineTypeLabel(
                    l10n,
                    medicine.medicineType,
                  ).toLowerCase(),
                )
              : l10n.reminderNotificationBody,
          scheduledDate: LocalNotificationService.nextOccurrence(
            hour: hour,
            minute: minute,
            now: tz.TZDateTime.now(tz.local),
          ),
          details: details,
          mode: scheduleMode,
        );
        scheduledIds.add(id);
      }
    } catch (_) {
      for (final id in scheduledIds) {
        try {
          await cancelAlarm(id);
        } catch (error) {
          AppLogger.error('MedicineReminderScheduler.cancel $id', error);
        }
      }
      rethrow;
    }
  }

  /// Cancels the scheduled alarms of [medicine].
  ///
  /// Only the first `floor(24 / interval)` stored ids were ever scheduled, so
  /// only those are cancelled. A failing platform call is logged and does not
  /// stop the remaining ids, mirroring the delete path in the controller.
  static Future<void> cancelMedicine(Medicine medicine) async {
    final interval = medicine.interval ?? 0;
    if (interval <= 0) {
      return;
    }
    final ids = medicine.notificationIDs ?? const <dynamic>[];
    final scheduled = (24 / interval).floor();
    final count = scheduled < ids.length ? scheduled : ids.length;
    for (var i = 0; i < count; i++) {
      final id = int.tryParse(ids[i].toString());
      if (id == null) {
        continue;
      }
      try {
        await cancelAlarm(id);
      } catch (error) {
        AppLogger.error('MedicineReminderScheduler.cancelMedicine $id', error);
      }
    }
  }

  /// Reschedules every saved medicine and returns the names that were skipped
  /// because exact alarms are not allowed.
  ///
  /// A denied permission leaves the medicine alarms unscheduled; there is no
  /// inexact fallback. Scheduling the same stored IDs twice replaces the same
  /// alarms instead of creating duplicates.
  static Future<List<String>> rescheduleSaved(
    List<Medicine> medicines,
    AppLocalizations l10n,
  ) async {
    final names = medicines
        .map((medicine) => medicine.medicineName ?? '')
        .where((name) => name.isNotEmpty)
        .toList();
    if (medicines.isEmpty) {
      return const <String>[];
    }
    if (!await canScheduleExact()) {
      return names;
    }
    final skipped = <String>[];
    for (final medicine in medicines) {
      try {
        await scheduleMedicine(medicine, l10n);
      } catch (error) {
        AppLogger.error('MedicineReminderScheduler.reschedule', error);
        final name = medicine.medicineName ?? '';
        if (name.isNotEmpty) {
          skipped.add(name);
        }
      }
    }
    return skipped;
  }

  @visibleForTesting
  static void resetForTest() {
    canScheduleExact = _canScheduleExact;
    requestExactAlarms = _requestExactAlarms;
    scheduleAlarm = _scheduleAlarm;
    cancelAlarm = _cancelAlarm;
  }
}
