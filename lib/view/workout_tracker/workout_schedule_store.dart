import 'package:flutter/foundation.dart';

import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_repository.dart';

/// Static façade over the single [WorkoutScheduleRepository] instance.
///
/// Callers outside the workout feature (home dashboard, achievements,
/// account-data scopes, tests) keep using these statics unchanged; widgets
/// inside the feature read the same instance through
/// `workoutScheduleProvider`.
class WorkoutScheduleStore {
  /// The one repository shared by this façade and the provider.
  static final WorkoutScheduleRepository instance = WorkoutScheduleRepository();

  static const String storageKey = WorkoutScheduleRepository.defaultStorageKey;

  /// Test seam for simulating storage write failures.
  @visibleForTesting
  static Future<void> Function(String key, Object value)? get writeOverride =>
      instance.writeOverride;

  @visibleForTesting
  static set writeOverride(
    Future<void> Function(String key, Object value)? override,
  ) =>
      instance.writeOverride = override;

  static List<WorkoutScheduleEntry> get entries => instance.entries;

  static int get nextId => instance.nextId;

  static int get revision => instance.revision;

  static Future<void> load() => instance.load();

  static Future<void> add(WorkoutScheduleEntry entry) => instance.add(entry);

  static Future<void> update(WorkoutScheduleEntry entry) =>
      instance.update(entry);

  static Future<void> remove(int id) => instance.remove(id);

  static List<WorkoutScheduleEntry> byDate(DateTime date) =>
      instance.byDate(date);

  static void clear() => instance.clear();

  @visibleForTesting
  static void resetForTest() => instance.resetForTest();
}
