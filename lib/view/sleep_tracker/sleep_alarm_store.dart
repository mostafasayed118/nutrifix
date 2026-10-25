import 'dart:async';

import 'package:fitness_workout_app_1/core/utils/app_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';

import 'models/sleep_alarm.dart';

class SleepAlarmStore {
  static const String storageKey = 'sleepAlarms';

  static final List<SleepAlarm> _alarms = <SleepAlarm>[];
  static bool _storageReady = false;
  static bool _loaded = false;
  static Future<void>? _loading;
  static int _nextId = 1;

  static List<SleepAlarm> get alarms => List<SleepAlarm>.unmodifiable(_alarms);

  static int get nextId => _nextId;

  static Future<void> load() {
    if (_loaded) {
      return Future<void>.value();
    }
    return _loading ??= _doLoad();
  }

  static Future<void> _doLoad() async {
    try {
      await GetStorage.init();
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
      _storageReady = true;
      _loaded = true;
    } catch (error) {
      _storageReady = false;
      AppLogger.error('SleepAlarmStore.load', error);
    } finally {
      _loading = null;
      _refreshNextId();
    }
  }

  static void add(SleepAlarm alarm) {
    _alarms.add(alarm);
    if (alarm.id >= _nextId) {
      _nextId = alarm.id + 1;
    }
    unawaited(_persist());
  }

  static void update(SleepAlarm alarm) {
    final index = _alarms.indexWhere((item) => item.id == alarm.id);
    if (index == -1) {
      return;
    }
    _alarms[index] = alarm;
    unawaited(_persist());
  }

  static void remove(int id) {
    _alarms.removeWhere((alarm) => alarm.id == id);
    unawaited(_persist());
  }

  static void clear() {
    _alarms.clear();
    _storageReady = false;
    _loaded = false;
    _nextId = 1;
  }

  @visibleForTesting
  static void resetForTest() => clear();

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
    if (!_storageReady) {
      return;
    }
    try {
      await GetStorage().write(
        storageKey,
        _alarms.map((alarm) => alarm.toJson()).toList(),
      );
    } catch (error) {
      AppLogger.error('SleepAlarmStore._persist', error);
    }
  }
}
