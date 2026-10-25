import 'package:fitness_workout_app_1/notification/local_notification_service.dart';
import 'package:fitness_workout_app_1/view/sleep_tracker/models/sleep_alarm.dart';
import 'package:fitness_workout_app_1/view/sleep_tracker/sleep_alarm_scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(() {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('UTC'));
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
