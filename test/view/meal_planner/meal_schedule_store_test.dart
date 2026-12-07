import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_store.dart';
import 'package:nutrifix/view/meal_planner/models/meal_schedule_entry.dart';

import '../../support/temp_storage.dart';

MealScheduleEntry _entry(
  int id, {
  required DateTime date,
  String mealType = 'Breakfast',
  String foodName = 'Oatmeal',
  int calories = 200,
  bool done = false,
}) {
  return MealScheduleEntry(
    id: id,
    date: date,
    mealType: mealType,
    foodName: foodName,
    calories: calories,
    done: done,
  );
}

void main() {
  setUpAll(() async {
    await initIsolatedAppStorage('meal_schedule_store');
  });

  setUp(() async {
    MealScheduleStore.resetForTest();
    await AppStorage().erase();
  });
  tearDown(MealScheduleStore.resetForTest);

  group('MealScheduleStore', () {
    test('nextId starts at 1 and advances past the highest id', () async {
      await MealScheduleStore.load();
      expect(MealScheduleStore.nextId, 1);

      await MealScheduleStore.add(
        _entry(MealScheduleStore.nextId, date: DateTime(2026, 10, 21)),
      );
      expect(MealScheduleStore.nextId, 2);

      await MealScheduleStore.add(_entry(10, date: DateTime(2026, 10, 21)));
      expect(MealScheduleStore.nextId, 11);
    });

    test('add, update and remove keep the in-memory list in sync', () async {
      await MealScheduleStore.load();
      final entry = _entry(1, date: DateTime(2026, 10, 21));

      await MealScheduleStore.add(entry);
      expect(MealScheduleStore.entries.single.foodName, 'Oatmeal');
      expect(MealScheduleStore.entries.single.done, isFalse);

      await MealScheduleStore.update(entry.copyWith(done: true));
      expect(MealScheduleStore.entries.single.done, isTrue);

      await MealScheduleStore.remove(1);
      expect(MealScheduleStore.entries, isEmpty);
    });

    test('a failed write restores the list and nextId and rethrows', () async {
      await MealScheduleStore.load();
      await MealScheduleStore.add(_entry(1, date: DateTime(2026, 10, 21)));

      MealScheduleStore.writeOverride = (key, value) async {
        // Mirrors `AppStorage.write`: the container map is filled before the
        // flush can fail.
        AppStorage().writeInMemory(key, value);
        throw StateError('write failed');
      };

      void expectSeededStorage() {
        final stored = AppStorage().read<List>(MealScheduleStore.storageKey);
        expect(stored, hasLength(1));
        expect((stored!.single as Map)['foodName'], 'Oatmeal');
      }

      await expectLater(
        MealScheduleStore.add(_entry(2, date: DateTime(2026, 10, 21))),
        throwsStateError,
      );
      expect(MealScheduleStore.entries.map((entry) => entry.id), <int>[1]);
      expect(MealScheduleStore.nextId, 2);
      expectSeededStorage();

      await expectLater(
        MealScheduleStore.update(
          _entry(1, date: DateTime(2026, 10, 21), done: true),
        ),
        throwsStateError,
      );
      expect(MealScheduleStore.entries.single.done, isFalse);
      expect(MealScheduleStore.nextId, 2);
      expectSeededStorage();

      await expectLater(
        MealScheduleStore.remove(1),
        throwsStateError,
      );
      expect(MealScheduleStore.entries.map((entry) => entry.id), <int>[1]);
      expect(MealScheduleStore.nextId, 2);
      expectSeededStorage();
    });

    test('a corrupt stored item is skipped without blocking valid entries',
        () async {
      await AppStorage().write(MealScheduleStore.storageKey, <Object>[
        <String, Object>{'id': 'broken'},
        <String, Object>{
          'id': 2,
          'date': '2026-10-21',
          'mealType': 'Lunch',
          'foodName': 'Rice',
          'calories': 300,
          'done': false,
        },
      ]);

      await MealScheduleStore.load();

      expect(MealScheduleStore.entries.map((entry) => entry.id), <int>[2]);
      expect(MealScheduleStore.nextId, 3);
    });

    test('byDate filters a single day and sorts by meal type', () async {
      await MealScheduleStore.load();
      final date = DateTime(2026, 10, 21);

      await MealScheduleStore.add(_entry(1, date: date, mealType: 'Snack'));
      await MealScheduleStore.add(_entry(2, date: date, mealType: 'Dinner'));
      await MealScheduleStore.add(_entry(3, date: date, mealType: 'Lunch'));
      await MealScheduleStore.add(_entry(4, date: date, mealType: 'Breakfast'));
      await MealScheduleStore.add(
        _entry(
          5,
          date: date.add(const Duration(days: 1)),
          mealType: 'Breakfast',
        ),
      );

      expect(
        MealScheduleStore.byDate(date).map((entry) => entry.id),
        <int>[4, 3, 2, 1],
      );
      expect(
        MealScheduleStore.byDate(date.add(const Duration(days: 1))).single.id,
        5,
      );
    });

    test('byDate reflects mutations after a cached read', () async {
      await MealScheduleStore.load();
      final date = DateTime(2026, 10, 21);

      expect(MealScheduleStore.byDate(date), isEmpty);

      final entry = _entry(1, date: date);
      await MealScheduleStore.add(entry);
      expect(MealScheduleStore.byDate(date), hasLength(1));

      await MealScheduleStore.update(entry.copyWith(done: true));
      expect(MealScheduleStore.byDate(date).single.done, isTrue);

      await MealScheduleStore.remove(1);
      expect(MealScheduleStore.byDate(date), isEmpty);
    });

    test('byDateAndType filters by day and matches type ignoring case',
        () async {
      await MealScheduleStore.load();
      final date = DateTime(2026, 10, 21);

      await MealScheduleStore.add(_entry(1, date: date, mealType: 'Breakfast'));
      await MealScheduleStore.add(_entry(2, date: date, mealType: 'Dinner'));
      await MealScheduleStore.add(_entry(3, date: date, mealType: 'Breakfast'));
      await MealScheduleStore.add(
        _entry(4, date: date.add(const Duration(days: 1))),
      );

      expect(
        MealScheduleStore.byDateAndType(date, 'breakfast')
            .map((entry) => entry.id),
        <int>[1, 3],
      );
      expect(MealScheduleStore.byDateAndType(date, 'Lunch'), isEmpty);
    });
  });
}
