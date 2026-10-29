import 'package:fitness_workout_app_1/common/common.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isSameCivilDay', () {
    test('compares the calendar date, not the time of day', () {
      expect(
        isSameCivilDay(DateTime(2026, 10, 29), DateTime(2026, 10, 29, 23, 59)),
        isTrue,
      );
      expect(
        isSameCivilDay(DateTime(2026, 10, 29, 12), DateTime(2026, 10, 29, 12)),
        isTrue,
      );
      expect(
        isSameCivilDay(DateTime(2026, 10, 29, 23, 59), DateTime(2026, 10, 30)),
        isFalse,
      );
      expect(
        isSameCivilDay(DateTime(2026, 10, 28, 23, 59), DateTime(2026, 10, 29)),
        isFalse,
      );
    });

    test('ignores the daylight-saving offset of the two instants', () {
      // In Egypt 2026-10-29 is 25 hours long, so these two midnights are
      // 25 elapsed hours apart while still being consecutive civil days.
      expect(
        isSameCivilDay(DateTime(2026, 10, 29, 23), DateTime(2026, 10, 29, 1)),
        isTrue,
      );
      expect(isSameCivilDay(DateTime(2026, 10, 30), DateTime(2026, 10, 29)),
          isFalse);
    });
  });

  group('isTomorrowRelativeTo', () {
    test('classifies the day after the reference date', () {
      final noon = DateTime(2026, 10, 29, 12);

      expect(isTomorrowRelativeTo(DateTime(2026, 10, 30), noon), isTrue);
      expect(isTomorrowRelativeTo(DateTime(2026, 10, 30, 0, 1), noon), isTrue);
      expect(
        isTomorrowRelativeTo(DateTime(2026, 10, 30, 23, 59), noon),
        isTrue,
      );
      expect(isTomorrowRelativeTo(DateTime(2026, 10, 29), noon), isFalse);
      expect(isTomorrowRelativeTo(DateTime(2026, 10, 31), noon), isFalse);
    });

    test('does not depend on the clock time of the reference day', () {
      // The old `.inDays == 1` check truncated: from noon, tomorrow's
      // midnight is 12 hours away and truncated to `0`.
      final tomorrow = DateTime(2026, 10, 30);
      for (var hour = 0; hour < 24; hour++) {
        final reference = DateTime(2026, 10, 29, hour);
        expect(
          isTomorrowRelativeTo(tomorrow, reference),
          isTrue,
          reason: 'reference at $reference',
        );
        expect(
          isSameCivilDay(DateTime(2026, 10, 29), reference),
          isTrue,
          reason: 'reference at $reference',
        );
      }
    });

    test('crosses the 2026-10-29 daylight-saving rollback', () {
      final endOfRollbackDay = DateTime(2026, 10, 29, 23, 59);
      final afterMidnight = DateTime(2026, 10, 30, 0, 1);

      expect(isTomorrowRelativeTo(afterMidnight, endOfRollbackDay), isTrue);
      expect(isSameCivilDay(afterMidnight, endOfRollbackDay), isFalse);
      expect(
        isYesterdayRelativeTo(DateTime(2026, 10, 29), afterMidnight),
        isTrue,
      );
      expect(
        isYesterdayRelativeTo(DateTime(2026, 10, 30), afterMidnight),
        isFalse,
      );
    });
  });

  group('isYesterdayRelativeTo', () {
    test('classifies the day before the reference date', () {
      final reference = DateTime(2026, 10, 29, 23, 59);

      expect(isYesterdayRelativeTo(DateTime(2026, 10, 28), reference), isTrue);
      expect(isYesterdayRelativeTo(DateTime(2026, 10, 28, 23, 59), reference),
          isTrue);
      expect(isYesterdayRelativeTo(DateTime(2026, 10, 29), reference), isFalse);
      expect(isYesterdayRelativeTo(DateTime(2026, 10, 27), reference), isFalse);
    });
  });

  group('DateTime getters', () {
    test('read the real clock through the civil-day helpers', () {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      expect(now.isToday, isTrue);
      expect(today.isToday, isTrue);
      expect(today.isTomorrow, isFalse);
      expect(DateTime(now.year, now.month, now.day + 1).isToday, isFalse);
      expect(DateTime(now.year, now.month, now.day + 1).isTomorrow, isTrue);
      expect(DateTime(now.year, now.month, now.day - 1).isTomorrow, isFalse);
    });
  });
}
