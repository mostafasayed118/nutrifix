import 'package:nutrifix/core/storage/snapshot_entry_store.dart';

import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';

/// Workout schedule entries persisted under one storage key.
///
/// All load/mutation/rollback machinery lives in [SnapshotEntryStore];
/// this class only supplies the entry conversions and the by-date query.
///
/// One instance exists in the app: [WorkoutScheduleStore.instance], which the
/// static façade and `workoutScheduleProvider` both expose.
class WorkoutScheduleRepository {
  /// The `AppStorage` key the entries persist under.
  ///
  /// Const so callers that need it in const contexts (account-data scopes)
  /// keep working; the instance exposes it as [storageKey].
  static const String defaultStorageKey = 'workoutSchedule';

  final SnapshotEntryStore<WorkoutScheduleEntry> _store =
      SnapshotEntryStore<WorkoutScheduleEntry>(
    storageKey: defaultStorageKey,
    storeName: 'WorkoutScheduleStore',
    idOf: (entry) => entry.id,
    fromJson: WorkoutScheduleEntry.fromJson,
    toJson: (entry) => entry.toJson(),
    trackRevision: true,
    maxEntries: kSnapshotHistoryLimit,
  );

  /// The `AppStorage` key the entries persist under.
  String get storageKey => defaultStorageKey;

  /// Test seam for simulating storage write failures. Unannotated here
  /// because the static façade is the public surface and carries the
  /// `@visibleForTesting` restriction on its forwarding accessor.
  Future<void> Function(String key, Object value)? get writeOverride =>
      _store.writeOverride;

  set writeOverride(
    Future<void> Function(String key, Object value)? override,
  ) =>
      _store.writeOverride = override;

  List<WorkoutScheduleEntry> get entries => _store.entries;

  int get nextId => _store.nextId;

  int get revision => _store.revision;

  Future<void> load() => _store.load();

  Future<void> add(WorkoutScheduleEntry entry) => _store.add(entry);

  Future<void> update(WorkoutScheduleEntry entry) => _store.update(entry);

  Future<void> remove(int id) => _store.remove(id);

  /// Memoized day query shared by the dashboard, achievements and the
  /// schedule views: re-scanning and re-sorting the whole history on every
  /// call is wasted work. The store revision invalidates it on any
  /// load/mutation/rollback.
  int _byDateRevision = -1;
  int _byDateDay = 0;
  List<WorkoutScheduleEntry> _byDateCache = const <WorkoutScheduleEntry>[];

  List<WorkoutScheduleEntry> byDate(DateTime date) {
    final day = date.year * 10000 + date.month * 100 + date.day;
    if (_byDateRevision == _store.revision && _byDateDay == day) {
      return List<WorkoutScheduleEntry>.of(_byDateCache);
    }
    final matches = _store.entries.where((entry) {
      return entry.date.year == date.year &&
          entry.date.month == date.month &&
          entry.date.day == date.day;
    }).toList();
    matches.sort((a, b) {
      final dateCompare = a.date.compareTo(b.date);
      if (dateCompare != 0) {
        return dateCompare;
      }
      final hourCompare = a.hour.compareTo(b.hour);
      if (hourCompare != 0) {
        return hourCompare;
      }
      return a.minute.compareTo(b.minute);
    });
    _byDateRevision = _store.revision;
    _byDateDay = day;
    _byDateCache = matches;
    // A fresh list keeps callers free to mutate their copy.
    return List<WorkoutScheduleEntry>.of(matches);
  }

  void clear() => _store.clear();

  void resetForTest() => _store.resetForTest();
}
