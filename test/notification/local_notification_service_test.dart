import 'package:fitness_workout_app_1/notification/local_notification_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(() {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('UTC'));
  });

  group('LocalNotificationService.nextOccurrence', () {
    test('returns later today when the time is still ahead', () {
      final result = LocalNotificationService.nextOccurrence(
        hour: 9,
        minute: 30,
        now: tz.TZDateTime(tz.UTC, 2026, 10, 20, 8, 0),
      );

      expect(result.year, 2026);
      expect(result.month, 10);
      expect(result.day, 20);
      expect(result.hour, 9);
      expect(result.minute, 30);
    });

    test('returns tomorrow when the time has passed today', () {
      final result = LocalNotificationService.nextOccurrence(
        hour: 9,
        minute: 30,
        now: tz.TZDateTime(tz.UTC, 2026, 10, 20, 10, 0),
      );

      expect(result.year, 2026);
      expect(result.month, 10);
      expect(result.day, 21);
      expect(result.hour, 9);
      expect(result.minute, 30);
    });

    test('returns tomorrow when now equals the time', () {
      final result = LocalNotificationService.nextOccurrence(
        hour: 9,
        minute: 30,
        now: tz.TZDateTime(tz.UTC, 2026, 10, 20, 9, 30),
      );

      expect(result.year, 2026);
      expect(result.month, 10);
      expect(result.day, 21);
      expect(result.hour, 9);
      expect(result.minute, 30);
    });
  });
}
