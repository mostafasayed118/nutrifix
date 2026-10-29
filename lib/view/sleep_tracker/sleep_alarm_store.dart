import 'package:fitness_workout_app_1/core/utils/app_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';

import 'models/sleep_alarm.dart';

class SleepAlarmStore {
  static const String storageKey = 'sleepAlarms';

  /// Test seam for simulating storage write failures.
  @visibleForTesting
  static Future<void> Function(String key, Object value)? writeOverride;

  static final List<SleepAlarm> _alarms = <SleepAlarm>[];
  static bool _loaded = false;
  static Future<void>? _loading;
  static int _nextId = 1;

  /// Bumped by [clear] so a load that started before a logout cannot commit
  /// the previous account's rows into the emptied store.
  static int _generation = 0;

  static List<SleepAlarm> get alarms => List<SleepAlarm>.unmodifiable(_alarms);

  static int get nextId => _nextId;

  static Future<void> load() {
    if (_loaded) {
      return Future<void>.value();
    }
    return _loading ??= _doLoad();
  }

  static Future<void> _doLoad() async {
    final generation = _generation;
    try {
      await GetStorage.init();
      if (generation != _generation) {
        return;
      }
      final stored = GetStorage().read(storageKey);
      if (stored is List) {
        final parsed = <SleepAlarm>[];
        for (final item in stored) {
          if (item is! Map) {
            continue;
          }
          try {
            parsed.add(SleepAlarm.fromJson(Map<String, dynamic>.from(item)));
          } catch (error) {
            AppLogger.error('SleepAlarmStore.load item', error);
          }
        }
        _alarms
          ..clear()
          ..addAll(parsed);
      }
      _loaded = true;
    } catch (error) {
      AppLogger.error('SleepAlarmStore.load', error);
    } finally {
      if (generation == _generation) {
        _loading = null;
        _refreshNextId();
      }
    }
  }

  static Future<void> add(SleepAlarm alarm) async {
    await load();
    final snapshot = List<SleepAlarm>.of(_alarms);
    final previousNextId = _nextId;
    _alarms.add(alarm);
    if (alarm.id >= _nextId) {
      _nextId = alarm.id + 1;
    }
    try {
      await _persist();
    } catch (error) {
      _alarms
        ..clear()
        ..addAll(snapshot);
      _nextId = previousNextId;
      // `write` already put the failed payload in the container map.
      GetStorage().writeInMemory(
        storageKey,
        snapshot.map((alarm) => alarm.toJson()).toList(),
      );
      rethrow;
    }
  }

  static Future<void> update(SleepAlarm alarm) async {
    await load();
    final index = _alarms.indexWhere((item) => item.id == alarm.id);
    if (index == -1) {
      return;
    }
    final snapshot = List<SleepAlarm>.of(_alarms);
    final previousNextId = _nextId;
    _alarms[index] = alarm;
    try {
      await _persist();
    } catch (error) {
      _alarms
        ..clear()
        ..addAll(snapshot);
      _nextId = previousNextId;
      // `write` already put the failed payload in the container map.
      GetStorage().writeInMemory(
        storageKey,
        snapshot.map((alarm) => alarm.toJson()).toList(),
      );
      rethrow;
    }
  }

  static Future<void> remove(int id) async {
    await load();
    final snapshot = List<SleepAlarm>.of(_alarms);
    final previousNextId = _nextId;
    _alarms.removeWhere((alarm) => alarm.id == id);
    try {
      await _persist();
    } catch (error) {
      _alarms
        ..clear()
        ..addAll(snapshot);
      _nextId = previousNextId;
      // `write` already put the failed payload in the container map.
      GetStorage().writeInMemory(
        storageKey,
        snapshot.map((alarm) => alarm.toJson()).toList(),
      );
      rethrow;
    }
  }

  static void clear() {
    _generation++;
    _alarms.clear();
    _loaded = false;
    _loading = null;
    _nextId = 1;
  }

  @visibleForTesting
  static void resetForTest() {
    clear();
    writeOverride = null;
  }

  static void _refreshNextId() {
    var highest = 0;
    for (final alarm in _alarms) {
      if (alarm.id > highest) {
        highest = alarm.id;
      }
    }
    _nextId = highest + 1;
  }

  static Future<void> _persist() async {
    final payload = _alarms.map((alarm) => alarm.toJson()).toList();
    final override = writeOverride;
    try {
      if (override != null) {
        await override(storageKey, payload);
        return;
      }
      await GetStorage().write(storageKey, payload);
    } catch (error) {
      AppLogger.error('SleepAlarmStore._persist', error);
      rethrow;
    }
  }
}
