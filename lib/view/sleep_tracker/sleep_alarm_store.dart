import 'package:flutter/foundation.dart';
import 'package:nutrifix/core/storage/snapshot_entry_store.dart';

import 'package:nutrifix/view/sleep_tracker/models/sleep_alarm.dart';

/// Sleep alarms persisted under one storage key.
///
/// All load/mutation/rollback machinery lives in [SnapshotEntryStore];
/// this class only supplies the entry conversions.
class SleepAlarmStore {
  static const String storageKey = 'sleepAlarms';

  static final SnapshotEntryStore<SleepAlarm> _store =
      SnapshotEntryStore<SleepAlarm>(
    storageKey: storageKey,
    storeName: 'SleepAlarmStore',
    idOf: (alarm) => alarm.id,
    fromJson: SleepAlarm.fromJson,
    toJson: (alarm) => alarm.toJson(),
    maxEntries: kSnapshotHistoryLimit,
  );

  /// Test seam for simulating storage write failures.
  @visibleForTesting
  static Future<void> Function(String key, Object value)? get writeOverride =>
      _store.writeOverride;

  @visibleForTesting
  static set writeOverride(
    Future<void> Function(String key, Object value)? override,
  ) =>
      _store.writeOverride = override;

  static List<SleepAlarm> get alarms => _store.entries;

  static int get nextId => _store.nextId;

  static Future<void> load() => _store.load();

  static Future<void> add(SleepAlarm alarm) => _store.add(alarm);

  static Future<void> update(SleepAlarm alarm) => _store.update(alarm);

  static Future<void> remove(int id) => _store.remove(id);

  static void clear() => _store.clear();

  @visibleForTesting
  static void resetForTest() => _store.resetForTest();
}
