import 'package:flutter/foundation.dart';

import 'package:nutrifix/view/meal_planner/meal_schedule_repository.dart';
import 'package:nutrifix/view/meal_planner/models/meal_schedule_entry.dart';

/// Static façade over the single [MealScheduleRepository] instance.
///
/// Callers outside the meal planner (home dashboard, achievements,
/// account-data scopes, tests) keep using these statics unchanged; widgets
/// inside the feature read the same instance through
/// `mealScheduleProvider`.
class MealScheduleStore {
  /// The one repository shared by this façade and the provider.
  static final MealScheduleRepository instance = MealScheduleRepository();

  static const String storageKey = MealScheduleRepository.defaultStorageKey;

  /// Test seam for simulating storage write failures.
  @visibleForTesting
  static Future<void> Function(String key, Object value)? get writeOverride =>
      instance.writeOverride;

  @visibleForTesting
  static set writeOverride(
    Future<void> Function(String key, Object value)? override,
  ) =>
      instance.writeOverride = override;

  static List<MealScheduleEntry> get entries => instance.entries;

  static int get nextId => instance.nextId;

  static int get revision => instance.revision;

  static Future<void> load() => instance.load();

  static Future<void> add(MealScheduleEntry entry) => instance.add(entry);

  static Future<void> update(MealScheduleEntry entry) => instance.update(entry);

  static Future<void> remove(int id) => instance.remove(id);

  static List<MealScheduleEntry> byDate(DateTime date) => instance.byDate(date);

  static List<MealScheduleEntry> byDateAndType(
    DateTime date,
    String mealType,
  ) =>
      instance.byDateAndType(date, mealType);

  static void clear() => instance.clear();

  @visibleForTesting
  static void resetForTest() => instance.resetForTest();
}
