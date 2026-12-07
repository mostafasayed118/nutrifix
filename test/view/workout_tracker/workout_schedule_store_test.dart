import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_store.dart';

import '../../support/temp_storage.dart';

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
  setUpAll(() async {
    await initIsolatedAppStorage('workout_schedule_store');
  });

  setUp(() async {
    WorkoutScheduleStore.resetForTest();
    await AppStorage().erase();
  });
  tearDown(WorkoutScheduleStore.resetForTest);

  group('WorkoutScheduleStore', () {
    test('nextId starts at 1 and advances past the highest id', () async {
      await WorkoutScheduleStore.load();
      expect(WorkoutScheduleStore.nextId, 1);

      await WorkoutScheduleStore.add(
        _entry(WorkoutScheduleStore.nextId, date: DateTime(2026, 10, 21)),
      );
      expect(WorkoutScheduleStore.nextId, 2);

      await WorkoutScheduleStore.add(_entry(10, date: DateTime(2026, 10, 21)));
      expect(WorkoutScheduleStore.nextId, 11);
    });

    test('a corrupt stored item is skipped without blocking valid entries',
        () async {
      await AppStorage().write(WorkoutScheduleStore.storageKey, <Object>[
        <String, Object>{'id': 'broken'},
        <String, Object>{
          'id': 2,
          'date': '2026-10-21',
          'hour': 9,
          'minute': 0,
          'title': 'Run',
          'done': false,
        },
      ]);

      await WorkoutScheduleStore.load();

      expect(WorkoutScheduleStore.entries.map((entry) => entry.id), <int>[2]);
      expect(WorkoutScheduleStore.nextId, 3);
    });

    test('add, update and remove keep the in-memory list in sync', () async {
      await WorkoutScheduleStore.load();
      final entry = _entry(1, date: DateTime(2026, 10, 21));

      await WorkoutScheduleStore.add(entry);
      expect(WorkoutScheduleStore.entries.single.id, 1);
      expect(WorkoutScheduleStore.entries.single.done, isFalse);

      await WorkoutScheduleStore.update(entry.copyWith(done: true));
      expect(WorkoutScheduleStore.entries.single.done, isTrue);

      await WorkoutScheduleStore.remove(1);
      expect(WorkoutScheduleStore.entries, isEmpty);
    });

    test('a failed write restores the list and nextId and rethrows', () async {
      await WorkoutScheduleStore.load();
      await WorkoutScheduleStore.add(_entry(1, date: DateTime(2026, 10, 21)));

      WorkoutScheduleStore.writeOverride = (key, value) async {
        // Mirrors `AppStorage.write`: the container map is filled before the
        // flush can fail.
        AppStorage().writeInMemory(key, value);
        throw StateError('write failed');
      };

      void expectSeededStorage() {
        final stored = AppStorage().read<List>(WorkoutScheduleStore.storageKey);
        expect(stored, hasLength(1));
        expect((stored!.single as Map)['title'], 'Workout');
      }

      await expectLater(
        WorkoutScheduleStore.add(_entry(2, date: DateTime(2026, 10, 21))),
        throwsStateError,
      );
      expect(WorkoutScheduleStore.entries.map((entry) => entry.id), <int>[1]);
      expect(WorkoutScheduleStore.nextId, 2);
      expectSeededStorage();

      await expectLater(
        WorkoutScheduleStore.update(
          _entry(1, date: DateTime(2026, 10, 21), title: 'Renamed'),
        ),
        throwsStateError,
      );
      expect(WorkoutScheduleStore.entries.single.title, 'Workout');
      expect(WorkoutScheduleStore.nextId, 2);
      expectSeededStorage();

      await expectLater(
        WorkoutScheduleStore.remove(1),
        throwsStateError,
      );
      expect(WorkoutScheduleStore.entries.map((entry) => entry.id), <int>[1]);
      expect(WorkoutScheduleStore.nextId, 2);
      expectSeededStorage();
    });

    test('add before load persists the entry', () async {
      await WorkoutScheduleStore.add(_entry(7, date: DateTime(2026, 10, 21)));

      final stored = AppStorage().read<List>(WorkoutScheduleStore.storageKey);
      expect(stored, hasLength(1));

      WorkoutScheduleStore.resetForTest();
      await WorkoutScheduleStore.load();

      expect(WorkoutScheduleStore.entries.map((entry) => entry.id), <int>[7]);
      expect(WorkoutScheduleStore.nextId, 8);
    });

    test('byDate filters a single day and sorts by time', () async {
      await WorkoutScheduleStore.load();
      final date = DateTime(2026, 10, 21);

      await WorkoutScheduleStore.add(_entry(1, date: date, hour: 15));
      await WorkoutScheduleStore.add(
          _entry(2, date: date, hour: 9, minute: 30));
      await WorkoutScheduleStore.add(
        _entry(3, date: date.add(const Duration(days: 1)), hour: 8),
      );
      await WorkoutScheduleStore.add(
          _entry(4, date: date, hour: 9, minute: 15));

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

    test('byDate reflects mutations after a cached read', () async {
      await WorkoutScheduleStore.load();
      final date = DateTime(2026, 10, 21);

      expect(WorkoutScheduleStore.byDate(date), isEmpty);

      await WorkoutScheduleStore.add(_entry(1, date: date, hour: 9));
      expect(
        WorkoutScheduleStore.byDate(date).map((entry) => entry.id),
        <int>[1],
      );

      await WorkoutScheduleStore.update(
        _entry(1, date: date, hour: 9, title: 'Renamed'),
      );
      expect(WorkoutScheduleStore.byDate(date).single.title, 'Renamed');

      await WorkoutScheduleStore.remove(1);
      expect(WorkoutScheduleStore.byDate(date), isEmpty);
    });

    test('legacy stored rows load with null metrics and survive an update',
        () async {
      await AppStorage().write(WorkoutScheduleStore.storageKey, <Object>[
        <String, Object>{
          'id': 2,
          'date': '2026-10-21T00:00:00.000',
          'hour': 9,
          'minute': 0,
          'title': 'Run',
          'done': true,
        },
      ]);

      await WorkoutScheduleStore.load();

      final entry = WorkoutScheduleStore.entries.single;
      expect(entry.title, 'Run');
      expect(entry.done, isTrue);
      expect(entry.caloriesKcal, isNull);
      expect(entry.durationMinutes, isNull);

      await WorkoutScheduleStore.update(entry.copyWith(title: 'Run 2'));

      final stored = AppStorage().read<List>(WorkoutScheduleStore.storageKey)!;
      final row = stored.single as Map;
      expect(row['title'], 'Run 2');
      expect(row['done'], isTrue);
      expect(row.containsKey('caloriesKcal'), isFalse);
      expect(row.containsKey('durationMinutes'), isFalse);
    });

    test('metrics save with the entry and reload after a fresh load', () async {
      await WorkoutScheduleStore.load();
      await WorkoutScheduleStore.add(
        WorkoutScheduleEntry(
          id: 1,
          date: DateTime(2026, 10, 21),
          hour: 9,
          minute: 0,
          title: 'Ride',
          caloriesKcal: 210,
          durationMinutes: 32,
        ),
      );

      WorkoutScheduleStore.resetForTest();
      await WorkoutScheduleStore.load();

      final entry = WorkoutScheduleStore.entries.single;
      expect(entry.caloriesKcal, 210);
      expect(entry.durationMinutes, 32);
    });
  });
}
