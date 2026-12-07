import 'package:flutter/foundation.dart';

import 'package:nutrifix/view/sleep_tracker/models/sleep_alarm.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_alarm_repository.dart';

/// Static façade over the single [SleepAlarmRepository] instance.
///
/// Callers outside the sleep feature (home dashboard, achievements,
/// account-data scopes, the alarm scheduler, tests) keep using these statics
/// unchanged; widgets inside the feature read the same instance through
/// `sleepAlarmProvider`.
class SleepAlarmStore {
  /// The one repository shared by this façade and the provider.
  static final SleepAlarmRepository instance = SleepAlarmRepository();

  static const String storageKey = SleepAlarmRepository.defaultStorageKey;

  /// Test seam for simulating storage write failures.
  @visibleForTesting
  static Future<void> Function(String key, Object value)? get writeOverride =>
      instance.writeOverride;

  @visibleForTesting
  static set writeOverride(
    Future<void> Function(String key, Object value)? override,
  ) =>
      instance.writeOverride = override;

  static List<SleepAlarm> get alarms => instance.alarms;

  static int get nextId => instance.nextId;

  static Future<void> load() => instance.load();

  static Future<void> add(SleepAlarm alarm) => instance.add(alarm);

  static Future<void> update(SleepAlarm alarm) => instance.update(alarm);

  static Future<void> remove(int id) => instance.remove(id);

  static void clear() => instance.clear();

  @visibleForTesting
  static void resetForTest() => instance.resetForTest();
}
