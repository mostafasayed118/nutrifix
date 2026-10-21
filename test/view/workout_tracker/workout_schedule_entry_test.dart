import 'package:fitness_workout_app_1/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WorkoutScheduleEntry', () {
    test('toJson/fromJson round-trips every field', () {
      final entry = WorkoutScheduleEntry(
        id: 7,
        date: DateTime(2026, 10, 21),
        hour: 18,
        minute: 45,
        title: 'Upper Body Workout',
        done: true,
      );

      final parsed = WorkoutScheduleEntry.fromJson(entry.toJson());

      expect(parsed.id, 7);
      expect(parsed.date, DateTime(2026, 10, 21));
      expect(parsed.hour, 18);
      expect(parsed.minute, 45);
      expect(parsed.title, 'Upper Body Workout');
      expect(parsed.done, isTrue);
    });

    test('copyWith(done) changes only the done flag', () {
      final entry = WorkoutScheduleEntry(
        id: 3,
        date: DateTime(2026, 10, 21),
        hour: 9,
        minute: 30,
        title: 'Ab Workout',
      );

      final completed = entry.copyWith(done: true);

      expect(completed.done, isTrue);
      expect(completed.id, 3);
      expect(completed.date, DateTime(2026, 10, 21));
      expect(completed.hour, 9);
      expect(completed.minute, 30);
      expect(completed.title, 'Ab Workout');
      expect(entry.done, isFalse);
    });
  });
}
