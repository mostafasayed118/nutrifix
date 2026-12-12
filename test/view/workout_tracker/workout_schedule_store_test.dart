import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_repository.dart';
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
    WorkoutScheduleStore.instance.resetForTest();
    await AppStorage().erase();
  });
  tearDown(WorkoutScheduleStore.instance.resetForTest);

  group('WorkoutScheduleStore', () {
    test('nextId starts at 1 and advances past the highest id', () async {
      await WorkoutScheduleStore.instance.load();
      expect(WorkoutScheduleStore.instance.nextId, 1);

      await WorkoutScheduleStore.instance.add(
        _entry(WorkoutScheduleStore.instance.nextId,
            date: DateTime(2026, 10, 21)),
      );
      expect(WorkoutScheduleStore.instance.nextId, 2);

      await WorkoutScheduleStore.instance
          .add(_entry(10, date: DateTime(2026, 10, 21)));
      expect(WorkoutScheduleStore.instance.nextId, 11);
    });

    test('a corrupt stored item is skipped without blocking valid entries',
        () async {
      await AppStorage()
          .write(WorkoutScheduleRepository.defaultStorageKey, <Object>[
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

      await WorkoutScheduleStore.instance.load();

      expect(WorkoutScheduleStore.instance.entries.map((entry) => entry.id),
          <int>[2]);
      expect(WorkoutScheduleStore.instance.nextId, 3);
    });

    test('add, update and remove keep the in-memory list in sync', () async {
      await WorkoutScheduleStore.instance.load();
      final entry = _entry(1, date: DateTime(2026, 10, 21));

      await WorkoutScheduleStore.instance.add(entry);
      expect(WorkoutScheduleStore.instance.entries.single.id, 1);
      expect(WorkoutScheduleStore.instance.entries.single.done, isFalse);

      await WorkoutScheduleStore.instance.update(entry.copyWith(done: true));
      expect(WorkoutScheduleStore.instance.entries.single.done, isTrue);

      await WorkoutScheduleStore.instance.remove(1);
      expect(WorkoutScheduleStore.instance.entries, isEmpty);
    });

    test('a failed write restores the list and nextId and rethrows', () async {
      await WorkoutScheduleStore.instance.load();
      await WorkoutScheduleStore.instance
          .add(_entry(1, date: DateTime(2026, 10, 21)));

      WorkoutScheduleStore.instance.writeOverride = (key, value) async {
        // Mirrors `AppStorage.write`: the container map is filled before the
        // flush can fail.
        AppStorage().writeInMemory(key, value);
        throw StateError('write failed');
      };

      void expectSeededStorage() {
        final stored = AppStorage()
            .read<List>(WorkoutScheduleRepository.defaultStorageKey);
        expect(stored, hasLength(1));
        expect((stored!.single as Map)['title'], 'Workout');
      }

      await expectLater(
        WorkoutScheduleStore.instance
            .add(_entry(2, date: DateTime(2026, 10, 21))),
        throwsStateError,
      );
      expect(WorkoutScheduleStore.instance.entries.map((entry) => entry.id),
          <int>[1]);
      expect(WorkoutScheduleStore.instance.nextId, 2);
      expectSeededStorage();

      await expectLater(
        WorkoutScheduleStore.instance.update(
          _entry(1, date: DateTime(2026, 10, 21), title: 'Renamed'),
        ),
        throwsStateError,
      );
      expect(WorkoutScheduleStore.instance.entries.single.title, 'Workout');
      expect(WorkoutScheduleStore.instance.nextId, 2);
      expectSeededStorage();

      await expectLater(
        WorkoutScheduleStore.instance.remove(1),
        throwsStateError,
      );
      expect(WorkoutScheduleStore.instance.entries.map((entry) => entry.id),
          <int>[1]);
      expect(WorkoutScheduleStore.instance.nextId, 2);
      expectSeededStorage();
    });

    test('add before load persists the entry', () async {
      await WorkoutScheduleStore.instance
          .add(_entry(7, date: DateTime(2026, 10, 21)));

      final stored =
          AppStorage().read<List>(WorkoutScheduleRepository.defaultStorageKey);
      expect(stored, hasLength(1));

      WorkoutScheduleStore.instance.resetForTest();
      await WorkoutScheduleStore.instance.load();

      expect(WorkoutScheduleStore.instance.entries.map((entry) => entry.id),
          <int>[7]);
      expect(WorkoutScheduleStore.instance.nextId, 8);
    });

    test('byDate filters a single day and sorts by time', () async {
      await WorkoutScheduleStore.instance.load();
      final date = DateTime(2026, 10, 21);

      await WorkoutScheduleStore.instance.add(_entry(1, date: date, hour: 15));
      await WorkoutScheduleStore.instance
          .add(_entry(2, date: date, hour: 9, minute: 30));
      await WorkoutScheduleStore.instance.add(
        _entry(3, date: date.add(const Duration(days: 1)), hour: 8),
      );
      await WorkoutScheduleStore.instance
          .add(_entry(4, date: date, hour: 9, minute: 15));

      expect(
        WorkoutScheduleStore.instance.byDate(date).map((entry) => entry.id),
        <int>[4, 2, 1],
      );
      expect(
        WorkoutScheduleStore.instance
            .byDate(date.add(const Duration(days: 1)))
            .single
            .id,
        3,
      );
    });

    test('byDate reflects mutations after a cached read', () async {
      await WorkoutScheduleStore.instance.load();
      final date = DateTime(2026, 10, 21);

      expect(WorkoutScheduleStore.instance.byDate(date), isEmpty);

      await WorkoutScheduleStore.instance.add(_entry(1, date: date, hour: 9));
      expect(
        WorkoutScheduleStore.instance.byDate(date).map((entry) => entry.id),
        <int>[1],
      );

      await WorkoutScheduleStore.instance.update(
        _entry(1, date: date, hour: 9, title: 'Renamed'),
      );
      expect(
          WorkoutScheduleStore.instance.byDate(date).single.title, 'Renamed');

      await WorkoutScheduleStore.instance.remove(1);
      expect(WorkoutScheduleStore.instance.byDate(date), isEmpty);
    });

    test('legacy stored rows load with null metrics and survive an update',
        () async {
      await AppStorage()
          .write(WorkoutScheduleRepository.defaultStorageKey, <Object>[
        <String, Object>{
          'id': 2,
          'date': '2026-10-21T00:00:00.000',
          'hour': 9,
          'minute': 0,
          'title': 'Run',
          'done': true,
        },
      ]);

      await WorkoutScheduleStore.instance.load();

      final entry = WorkoutScheduleStore.instance.entries.single;
      expect(entry.title, 'Run');
      expect(entry.done, isTrue);
      expect(entry.caloriesKcal, isNull);
      expect(entry.durationMinutes, isNull);

      await WorkoutScheduleStore.instance
          .update(entry.copyWith(title: 'Run 2'));

      final stored =
          AppStorage().read<List>(WorkoutScheduleRepository.defaultStorageKey)!;
      final row = stored.single as Map;
      expect(row['title'], 'Run 2');
      expect(row['done'], isTrue);
      expect(row.containsKey('caloriesKcal'), isFalse);
      expect(row.containsKey('durationMinutes'), isFalse);
    });

    test('metrics save with the entry and reload after a fresh load', () async {
      await WorkoutScheduleStore.instance.load();
      await WorkoutScheduleStore.instance.add(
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

      WorkoutScheduleStore.instance.resetForTest();
      await WorkoutScheduleStore.instance.load();

      final entry = WorkoutScheduleStore.instance.entries.single;
      expect(entry.caloriesKcal, 210);
      expect(entry.durationMinutes, 32);
    });
  });
}
