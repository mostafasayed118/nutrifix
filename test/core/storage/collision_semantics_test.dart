// P30 collision semantics, decided by the owner on 2026-12-10:
// an add with a duplicate id is rejected with an error, and an update
// with a non-existent id fails with a not-found error. No silent
// overwrite, no silent no-op, no upsert.
//
// SnapshotEntryStore is the one implementation behind the four snapshot
// facades (WorkoutScheduleRepository, MealScheduleRepository,
// SleepAlarmRepository, ProgressPhotoRepository), so the strict rules
// are proven here plus once per facade that overrides add/update
// (ProgressPhotoRepository has no update).
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/storage/snapshot_entry_store.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_repository.dart';
import 'package:nutrifix/view/meal_planner/models/meal_schedule_entry.dart';
import 'package:nutrifix/view/photo_progress/models/progress_photo.dart';
import 'package:nutrifix/view/photo_progress/progress_photo_repository.dart';
import 'package:nutrifix/view/sleep_tracker/models/sleep_alarm.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_alarm_repository.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_repository.dart';

import '../../support/temp_storage.dart';

SnapshotEntryStore<int> _ints() {
  return SnapshotEntryStore<int>(
    storageKey: 'collisionInts',
    storeName: 'CollisionTest',
    idOf: (entry) => entry,
    fromJson: (json) => json['id'] as int,
    toJson: (entry) => <String, dynamic>{'id': entry},
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedAppStorage('collision_semantics');
  });

  setUp(() async {
    await AppStorage().erase();
  });

  group('SnapshotEntryStore.add rejects a duplicate id', () {
    test('the existing entry is unchanged and nothing is persisted', () async {
      final store = _ints();
      await store.add(1);
      await store.add(2);

      await expectLater(store.add(2), throwsStateError);

      expect(store.entries, <int>[1, 2]);
      final persisted = AppStorage().read<List>('collisionInts');
      expect(
        persisted!.map((item) => (item as Map)['id']).toList(),
        <int>[1, 2],
      );
    });

    test('a fresh id still adds exactly as before', () async {
      final store = _ints();
      await store.add(5);

      expect(store.entries, <int>[5]);
      expect(store.nextId, 6);
    });
  });

  group('SnapshotEntryStore.update rejects a missing id', () {
    test('nothing is created and the store is unchanged', () async {
      final store = _ints();
      await store.add(1);

      await expectLater(store.update(9), throwsStateError);

      expect(store.entries, <int>[1]);
      final persisted = AppStorage().read<List>('collisionInts');
      expect(
        persisted!.map((item) => (item as Map)['id']).toList(),
        <int>[1],
      );
    });

    test('an existing id still updates exactly as before', () async {
      final store = _ints();
      await store.add(1);
      await store.update(1);

      expect(store.entries, <int>[1]);
    });
  });

  group('the facades forward the strict rules', () {
    test('WorkoutScheduleRepository rejects a duplicate add', () async {
      final repository = WorkoutScheduleRepository();
      final entry = WorkoutScheduleEntry(
        id: 3,
        date: DateTime(2026, 12, 10),
        hour: 9,
        minute: 30,
        title: 'Run',
      );
      await repository.add(entry);

      await expectLater(repository.add(entry), throwsStateError);
      expect(repository.entries, hasLength(1));
    });

    test('WorkoutScheduleRepository rejects an update of a missing entry',
        () async {
      final repository = WorkoutScheduleRepository();
      final ghost = WorkoutScheduleEntry(
        id: 99,
        date: DateTime(2026, 12, 10),
        hour: 9,
        minute: 30,
        title: 'Ghost',
      );

      await expectLater(repository.update(ghost), throwsStateError);
      expect(repository.entries, isEmpty);
    });

    test('MealScheduleRepository rejects a duplicate add', () async {
      final repository = MealScheduleRepository();
      final entry = MealScheduleEntry(
        id: 4,
        date: DateTime(2026, 12, 10),
        mealType: 'Lunch',
        foodName: 'Salad',
        calories: 300,
      );
      await repository.add(entry);

      await expectLater(repository.add(entry), throwsStateError);
      expect(repository.entries, hasLength(1));
    });

    test('MealScheduleRepository rejects an update of a missing entry',
        () async {
      final repository = MealScheduleRepository();
      final ghost = MealScheduleEntry(
        id: 99,
        date: DateTime(2026, 12, 10),
        mealType: 'Lunch',
        foodName: 'Ghost',
        calories: 1,
      );

      await expectLater(repository.update(ghost), throwsStateError);
      expect(repository.entries, isEmpty);
    });

    test('SleepAlarmRepository rejects a duplicate add', () async {
      final repository = SleepAlarmRepository();
      final alarm = SleepAlarm(
        id: 7,
        bedHour: 22,
        bedMinute: 0,
        wakeHour: 6,
        wakeMinute: 0,
      );
      await repository.add(alarm);

      await expectLater(repository.add(alarm), throwsStateError);
      expect(repository.alarms, hasLength(1));
    });

    test('SleepAlarmRepository rejects an update of a missing alarm', () async {
      final repository = SleepAlarmRepository();
      final ghost = SleepAlarm(
        id: 99,
        bedHour: 22,
        bedMinute: 0,
        wakeHour: 6,
        wakeMinute: 0,
      );

      await expectLater(repository.update(ghost), throwsStateError);
      expect(repository.alarms, isEmpty);
    });

    test('ProgressPhotoRepository rejects a duplicate add', () async {
      final repository = ProgressPhotoRepository();
      final photo = ProgressPhoto(
        id: 8,
        path: '/tmp/p.jpg',
        date: DateTime(2026, 12, 10),
      );
      await repository.add(photo);

      await expectLater(repository.add(photo), throwsStateError);
      expect(repository.photos, hasLength(1));
    });
  });
}
