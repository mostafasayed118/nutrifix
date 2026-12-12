import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/notification/local_notification_service.dart';
import 'package:nutrifix/view/sleep_tracker/models/sleep_alarm.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_alarm_scheduler.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_alarm_store.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../support/temp_storage.dart';

void main() {
  setUpAll(() async {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.UTC);
    await initIsolatedAppStorage('sleep_alarm_scheduler');
  });

  test('the vibrate choice round-trips and defaults on for legacy alarms', () {
    final alarm = SleepAlarm(
      id: 1,
      bedHour: 21,
      bedMinute: 0,
      wakeHour: 6,
      wakeMinute: 0,
      vibrate: false,
    );
    expect(SleepAlarm.fromJson(alarm.toJson()).vibrate, isFalse);

    final legacy = SleepAlarm.fromJson(const <String, dynamic>{
      'id': 2,
      'bedHour': 21,
      'bedMinute': 0,
      'wakeHour': 6,
      'wakeMinute': 0,
      'days': <int>[],
      'enabled': true,
    });
    expect(legacy.vibrate, isTrue);
  });

  test('notification details follow the vibrate choice', () {
    final quiet = SleepAlarmScheduler.detailsFor(
      SleepAlarm(
        id: 1,
        bedHour: 21,
        bedMinute: 0,
        wakeHour: 6,
        wakeMinute: 0,
        vibrate: false,
      ),
    );
    expect(quiet.android!.enableVibration, isFalse);

    final loud = SleepAlarmScheduler.detailsFor(
      SleepAlarm(
        id: 1,
        bedHour: 21,
        bedMinute: 0,
        wakeHour: 6,
        wakeMinute: 0,
        vibrate: true,
      ),
    );
    expect(loud.android!.enableVibration, isTrue);
    expect(loud.android!.vibrationPattern, isNotEmpty);
  });

  test(
      'rescheduleEnabled only schedules enabled alarms and survives '
      'per-alarm failures', () async {
    SleepAlarmStore.instance.resetForTest();
    await AppStorage().erase();
    addTearDown(() {
      SleepAlarmStore.instance.resetForTest();
    });
    await SleepAlarmStore.instance.load();
    await SleepAlarmStore.instance.add(
      SleepAlarm(
        id: 1,
        bedHour: 21,
        bedMinute: 0,
        wakeHour: 6,
        wakeMinute: 0,
      ),
    );
    await SleepAlarmStore.instance.add(
      SleepAlarm(
        id: 2,
        bedHour: 22,
        bedMinute: 0,
        wakeHour: 7,
        wakeMinute: 0,
        enabled: false,
      ),
    );

    var permissionCalls = 0;
    final original = SleepAlarmScheduler.requestPermission;
    SleepAlarmScheduler.requestPermission = () async {
      permissionCalls++;
      return true;
    };
    addTearDown(() => SleepAlarmScheduler.requestPermission = original);

    // The platform plugin is absent in tests, so scheduling the enabled
    // alarm fails; rescheduling must log and continue, not throw.
    await SleepAlarmScheduler.rescheduleEnabled();

    expect(permissionCalls, 1);
  });

  test('schedule refuses to run when the local time zone is unknown', () async {
    LocalNotificationService.timeZoneFallback = true;
    addTearDown(() => LocalNotificationService.timeZoneFallback = false);

    await expectLater(
      SleepAlarmScheduler.schedule(
        SleepAlarm(
          id: 1,
          bedHour: 21,
          bedMinute: 0,
          wakeHour: 6,
          wakeMinute: 0,
        ),
      ),
      throwsA(isA<LocalTimeZoneUnavailableException>()),
    );
  });

  test('schedule refuses to run without notification permission', () async {
    final original = SleepAlarmScheduler.requestPermission;
    SleepAlarmScheduler.requestPermission = () async => false;
    addTearDown(() => SleepAlarmScheduler.requestPermission = original);

    await expectLater(
      SleepAlarmScheduler.schedule(
        SleepAlarm(
          id: 1,
          bedHour: 21,
          bedMinute: 0,
          wakeHour: 6,
          wakeMinute: 0,
        ),
      ),
      throwsA(isA<SleepAlarmPermissionException>()),
    );
  });

  group('SleepAlarmScheduler.nextForDay', () {
    test('same weekday with a future time returns today', () {
      final now = tz.TZDateTime(tz.UTC, 2026, 10, 19, 8, 0);

      final result = SleepAlarmScheduler.nextForDay(
        now,
        DateTime.monday,
        9,
        30,
      );

      expect(result.year, 2026);
      expect(result.month, 10);
      expect(result.day, 19);
      expect(result.hour, 9);
      expect(result.minute, 30);
      expect(result.weekday, DateTime.monday);
    });

    test('same weekday with a past time returns next week', () {
      final now = tz.TZDateTime(tz.UTC, 2026, 10, 19, 10, 0);

      final result = SleepAlarmScheduler.nextForDay(
        now,
        DateTime.monday,
        9,
        30,
      );

      expect(result.year, 2026);
      expect(result.month, 10);
      expect(result.day, 26);
      expect(result.hour, 9);
      expect(result.minute, 30);
      expect(result.weekday, DateTime.monday);
    });

    test('different weekday returns the correct offset', () {
      final now = tz.TZDateTime(tz.UTC, 2026, 10, 19, 8, 0);

      final result = SleepAlarmScheduler.nextForDay(
        now,
        DateTime.wednesday,
        9,
        30,
      );

      expect(result.day, 21);
      expect(result.weekday, DateTime.wednesday);
      expect(result.hour, 9);
      expect(result.minute, 30);
    });

    test('a weekday already passed advances into the next week', () {
      final now = tz.TZDateTime(tz.UTC, 2026, 10, 21, 8, 0);

      final result = SleepAlarmScheduler.nextForDay(
        now,
        DateTime.monday,
        9,
        30,
      );

      expect(result.day, 26);
      expect(result.weekday, DateTime.monday);
    });
  });
}
