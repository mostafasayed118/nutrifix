// P31: the plan store must be a single DI-provided instance per pipeline
// with a store-level generation guard, so an operation that started
// before an account switch cannot commit after it. Before this wave each
// view-model getter built a fresh SavedPlanStore, so no shared guard
// state existed at store level.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/ai/saved_plan_store.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/storage/storage.dart';
import 'package:nutrifix/river_meal/features/viewmodels/meal_plan_viewmodel.dart';
import 'package:nutrifix/river_workout/features/viewmodels/workout_plan_viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_river.dart';
import '../../support/temp_storage.dart';

const _key = 'savedPlansGeneration';

/// Delegates to the real [AppStorage] singleton but gates [ensureReady]
/// behind a test-controlled completer, so a save can be held in flight
/// while the test invalidates the store (the account switch).
class _GatedStorage extends Fake implements Storage {
  _GatedStorage(this.gate);

  final Completer<bool>? gate;

  @override
  Future<bool> ensureReady() => gate?.future ?? AppStorage().ensureReady();

  @override
  bool get isReady => AppStorage().isReady;

  @override
  T? read<T>(String key) => AppStorage().read<T>(key);

  @override
  Future<void> write(String key, Object? value) =>
      AppStorage().write(key, value);

  @override
  void writeInMemory(String key, Object? value) =>
      AppStorage().writeInMemory(key, value);

  @override
  Future<void> remove(String key) => AppStorage().remove(key);

  @override
  Future<void> erase() => AppStorage().erase();

  @override
  Iterable<String> getKeys() => AppStorage().getKeys();

  @override
  Object? getRaw(String key) => AppStorage().getRaw(key);

  @override
  Future<bool> setRaw(String key, Object? value) =>
      AppStorage().setRaw(key, value);

  @override
  Future<bool> containsRaw(String key) => AppStorage().containsRaw(key);

  @override
  Future<bool> removeRaw(String key) => AppStorage().removeRaw(key);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedAppStorage('saved_plan_generation');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    MealPlanViewModel.writeOverride = null;
    WorkoutPlanViewModel.writeOverride = null;
    await AppStorage().erase();
  });

  tearDown(() {
    MealPlanViewModel.writeOverride = null;
    WorkoutPlanViewModel.writeOverride = null;
  });

  test('the DI providers hand out one shared store instance per pipeline',
      () async {
    final container = ProviderContainer(
      overrides: [
        riverAiServiceProvider.overrideWithValue(riverReturning('x')),
      ],
    );
    addTearDown(container.dispose);

    final mealA = container.read(mealSavedPlanStoreProvider);
    final mealB = container.read(mealSavedPlanStoreProvider);
    final workoutA = container.read(workoutSavedPlanStoreProvider);
    final workoutB = container.read(workoutSavedPlanStoreProvider);

    expect(identical(mealA, mealB), isTrue);
    expect(identical(workoutA, workoutB), isTrue);
    expect(mealA.storageKey, 'mealPlans');
    expect(workoutA.storageKey, 'workoutPlans');
    expect(identical(mealA, workoutA), isFalse);
  });

  test('each view model exposes the same store instance on every access',
      () async {
    final container = ProviderContainer(
      overrides: [
        riverAiServiceProvider.overrideWithValue(riverReturning('x')),
      ],
    );
    addTearDown(container.dispose);

    final meal = container.read(mealPlanProvider.notifier);
    final workout = container.read(workoutPlanProvider.notifier);

    expect(identical(meal.savedPlans, meal.savedPlans), isTrue);
    expect(identical(workout.savedPlans, workout.savedPlans), isTrue);
    expect(
        identical(meal.savedPlans, container.read(mealSavedPlanStoreProvider)),
        isTrue);
    expect(
      identical(
          workout.savedPlans, container.read(workoutSavedPlanStoreProvider)),
      isTrue,
    );
  });

  test('a save started before invalidation cannot commit after it', () async {
    final gate = Completer<bool>();
    final store = SavedPlanStore(
      storageKey: _key,
      storage: _GatedStorage(gate),
    );

    final pending = store.save(title: 'Old account plan', description: 'D');
    store.invalidate();
    gate.complete(true);

    await expectLater(pending, throwsStateError);
    expect(store.read(), isEmpty);
    expect(AppStorage().read<Object?>(_key), isNull);
  });

  test('a delete started before invalidation cannot commit after it', () async {
    await SavedPlanStore(storageKey: _key)
        .save(title: 'Keep', description: 'D');

    final gate = Completer<bool>();
    final store = SavedPlanStore(
      storageKey: _key,
      storage: _GatedStorage(gate),
    );
    final pending = store.deleteAt(0);
    store.invalidate();
    gate.complete(true);

    await expectLater(pending, throwsStateError);
    expect(store.read().single['title'], 'Keep');
  });

  test('after invalidation, new operations commit against the new generation',
      () async {
    final store = SavedPlanStore(storageKey: _key);
    store.invalidate();

    await store.save(title: 'New account plan', description: 'D');

    expect(store.read().single['title'], 'New account plan');
  });

  test('a mutable writeOverride is consulted on every write', () async {
    var calls = 0;
    final store = SavedPlanStore(storageKey: _key);
    store.writeOverride = (key, value) async {
      calls++;
      AppStorage().writeInMemory(key, value);
    };

    await store.save(title: 'One', description: 'D1');
    store.writeOverride = (key, value) async {
      calls++;
      throw Exception('disk full');
    };

    await expectLater(
      store.save(title: 'Two', description: 'D2'),
      throwsA(isA<Exception>()),
    );

    expect(calls, 2);
    expect(store.read().single['title'], 'One');
  });
}
