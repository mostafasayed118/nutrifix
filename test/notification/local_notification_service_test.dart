import 'package:nutrifix/notification/local_notification_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

const _tap = NotificationResponse(
  notificationResponseType: NotificationResponseType.selectedNotification,
);

void main() {
  setUpAll(() {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.UTC);
  });

  test('the shipped database resolves real platform zone ids', () {
    for (final name in <String>[
      'Europe/Amsterdam',
      'Europe/Copenhagen',
      'Europe/Oslo',
      'Europe/Stockholm',
      'Atlantic/Reykjavik',
      'Asia/Kuala_Lumpur',
      'Africa/Accra',
      'US/Eastern',
      'UTC',
      'GMT',
    ]) {
      expect(tz.getLocation(name).name, name);
    }
  });

  group('LocalNotificationService.history', () {
    setUp(LocalNotificationService.clearHistory);
    tearDown(LocalNotificationService.clearHistory);

    test('records a tap with the time it was received', () {
      final before = DateTime.now();

      LocalNotificationService.onTap(_tap);

      expect(LocalNotificationService.history.value, hasLength(1));
      expect(
        LocalNotificationService.history.value.first.receivedAt
            .isBefore(before),
        isFalse,
      );
    });

    test('keeps the newest tap first', () async {
      LocalNotificationService.onTap(_tap);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      LocalNotificationService.onTap(_tap);

      final history = LocalNotificationService.history.value;
      expect(history, hasLength(2));
      expect(history.first.receivedAt.isAfter(history.last.receivedAt), isTrue);
    });

    test('caps the history at 20 entries', () {
      for (var i = 0; i < 21; i++) {
        LocalNotificationService.onTap(_tap);
      }

      expect(
        LocalNotificationService.history.value,
        hasLength(LocalNotificationService.historyLimit),
      );
      expect(LocalNotificationService.historyLimit, 20);
    });

    test('clearHistory empties the history', () {
      LocalNotificationService.onTap(_tap);

      LocalNotificationService.clearHistory();

      expect(LocalNotificationService.history.value, isEmpty);
    });

    test('still forwards the tap to the stream', () async {
      final received = <NotificationResponse>[];
      final subscription =
          LocalNotificationService.streamController.stream.listen(received.add);
      addTearDown(subscription.cancel);

      LocalNotificationService.onTap(_tap);
      await Future<void>.delayed(Duration.zero);

      expect(received, hasLength(1));
    });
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
