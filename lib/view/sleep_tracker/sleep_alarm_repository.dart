import 'package:nutrifix/core/storage/snapshot_entry_store.dart';

import 'package:nutrifix/view/sleep_tracker/models/sleep_alarm.dart';

/// Sleep alarms persisted under one storage key.
///
/// All load/mutation/rollback machinery lives in [SnapshotEntryStore];
/// this class only supplies the entry conversions.
///
/// One instance exists in the app: [SleepAlarmStore.instance], which the
/// static façade and `sleepAlarmProvider` both expose.
class SleepAlarmRepository {
  /// The `AppStorage` key the alarms persist under.
  ///
  /// Const so callers that need it in const contexts (account-data scopes)
  /// keep working; the instance exposes it as [storageKey].
  static const String defaultStorageKey = 'sleepAlarms';

  final SnapshotEntryStore<SleepAlarm> _store = SnapshotEntryStore<SleepAlarm>(
    storageKey: defaultStorageKey,
    storeName: 'SleepAlarmStore',
    idOf: (alarm) => alarm.id,
    fromJson: SleepAlarm.fromJson,
    toJson: (alarm) => alarm.toJson(),
    maxEntries: kSnapshotHistoryLimit,
  );

  /// The `AppStorage` key the alarms persist under.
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

  List<SleepAlarm> get alarms => _store.entries;

  int get nextId => _store.nextId;

  Future<void> load() => _store.load();

  Future<void> add(SleepAlarm alarm) => _store.add(alarm);

  Future<void> update(SleepAlarm alarm) => _store.update(alarm);

  Future<void> remove(int id) => _store.remove(id);

  void clear() => _store.clear();

  void resetForTest() => _store.resetForTest();
}
