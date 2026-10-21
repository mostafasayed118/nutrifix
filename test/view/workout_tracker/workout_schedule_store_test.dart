import 'package:fitness_workout_app_1/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:fitness_workout_app_1/view/workout_tracker/workout_schedule_store.dart';
import 'package:flutter_test/flutter_test.dart';

WorkoutScheduleEntry _entry(
  int id, {
  required DateTime date,
  int hour = 9,
  int minute = 0,
  String title = 'Workout',
  bool done = false,
}) {
  return WorkoutScheduleEntry(
    id: id,
    date: date,
    hour: hour,
    minute: minute,
    title: title,
    done: done,
  );
}

void main() {
  setUp(WorkoutScheduleStore.resetForTest);
  tearDown(WorkoutScheduleStore.resetForTest);

  group('WorkoutScheduleStore', () {
    test('nextId starts at 1 and advances past the highest id', () async {
      await WorkoutScheduleStore.load();
      expect(WorkoutScheduleStore.nextId, 1);

      WorkoutScheduleStore.add(
        _entry(WorkoutScheduleStore.nextId, date: DateTime(2026, 10, 21)),
      );
      expect(WorkoutScheduleStore.nextId, 2);

      WorkoutScheduleStore.add(_entry(10, date: DateTime(2026, 10, 21)));
      expect(WorkoutScheduleStore.nextId, 11);
    });

    test('add, update and remove keep the in-memory list in sync', () async {
      await WorkoutScheduleStore.load();
      final entry = _entry(1, date: DateTime(2026, 10, 21));

      WorkoutScheduleStore.add(entry);
      expect(WorkoutScheduleStore.entries.single.id, 1);
      expect(WorkoutScheduleStore.entries.single.done, isFalse);

      WorkoutScheduleStore.update(entry.copyWith(done: true));
      expect(WorkoutScheduleStore.entries.single.done, isTrue);

      WorkoutScheduleStore.remove(1);
      expect(WorkoutScheduleStore.entries, isEmpty);
    });

    test('byDate filters a single day and sorts by time', () async {
      await WorkoutScheduleStore.load();
      final date = DateTime(2026, 10, 21);

      WorkoutScheduleStore.add(_entry(1, date: date, hour: 15));
      WorkoutScheduleStore.add(_entry(2, date: date, hour: 9, minute: 30));
      WorkoutScheduleStore.add(
        _entry(3, date: date.add(const Duration(days: 1)), hour: 8),
      );
      WorkoutScheduleStore.add(_entry(4, date: date, hour: 9, minute: 15));

      expect(
        WorkoutScheduleStore.byDate(date).map((entry) => entry.id),
        <int>[4, 2, 1],
      );
      expect(
        WorkoutScheduleStore.byDate(date.add(const Duration(days: 1)))
            .single
            .id,
        3,
      );
    });
  });
}
