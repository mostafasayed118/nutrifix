import 'package:nutrifix/core/storage/snapshot_entry_store.dart';

import 'package:nutrifix/view/meal_planner/models/meal_schedule_entry.dart';

/// Meal schedule entries persisted under one storage key.
///
/// All load/mutation/rollback machinery lives in [SnapshotEntryStore];
/// this class only supplies the entry conversions and the by-date queries.
///
/// One instance exists in the app: [MealScheduleStore.instance], which the
/// static façade and `mealScheduleProvider` both expose.
class MealScheduleRepository {
  /// The `AppStorage` key the entries persist under.
  ///
  /// Const so callers that need it in const contexts (account-data scopes)
  /// keep working; the instance exposes it as [storageKey].
  static const String defaultStorageKey = 'mealSchedule';

  final SnapshotEntryStore<MealScheduleEntry> _store =
      SnapshotEntryStore<MealScheduleEntry>(
    storageKey: defaultStorageKey,
    storeName: 'MealScheduleStore',
    idOf: (entry) => entry.id,
    fromJson: MealScheduleEntry.fromJson,
    toJson: (entry) => entry.toJson(),
    // byDate memoizes on the revision, so mutations must bump it.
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

  List<MealScheduleEntry> get entries => _store.entries;

  int get nextId => _store.nextId;

  int get revision => _store.revision;

  Future<void> load() => _store.load();

  Future<void> add(MealScheduleEntry entry) => _store.add(entry);

  Future<void> update(MealScheduleEntry entry) => _store.update(entry);

  Future<void> remove(int id) => _store.remove(id);

  /// Memoized day query: the planner reaches [byDate] from build paths, so
  /// re-scanning and re-sorting the whole history every frame is wasted work.
  /// The store revision invalidates it on any load/mutation/rollback.
  int _byDateRevision = -1;
  int _byDateDay = 0;
  List<MealScheduleEntry> _byDateCache = const <MealScheduleEntry>[];

  List<MealScheduleEntry> byDate(DateTime date) {
    final day = date.year * 10000 + date.month * 100 + date.day;
    if (_byDateRevision == _store.revision && _byDateDay == day) {
      return List<MealScheduleEntry>.of(_byDateCache);
    }
    final matches = _store.entries.where((entry) {
      return entry.date.year == date.year &&
          entry.date.month == date.month &&
          entry.date.day == date.day;
    }).toList();
    matches.sort((a, b) {
      final typeCompare = _mealTypeRank(a.mealType).compareTo(
        _mealTypeRank(b.mealType),
      );
      if (typeCompare != 0) {
        return typeCompare;
      }
      return a.id.compareTo(b.id);
    });
    _byDateRevision = _store.revision;
    _byDateDay = day;
    _byDateCache = matches;
    // A fresh list keeps callers free to mutate their copy.
    return List<MealScheduleEntry>.of(matches);
  }

  List<MealScheduleEntry> byDateAndType(
    DateTime date,
    String mealType,
  ) {
    return byDate(date)
        .where(
          (entry) => entry.mealType.toLowerCase() == mealType.toLowerCase(),
        )
        .toList();
  }

  void clear() => _store.clear();

  void resetForTest() => _store.resetForTest();

  int _mealTypeRank(String mealType) {
    final index = MealScheduleEntry.mealTypes.indexOf(mealType);
    return index == -1 ? MealScheduleEntry.mealTypes.length : index;
  }
}
