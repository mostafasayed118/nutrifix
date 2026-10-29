import 'package:fitness_workout_app_1/core/utils/app_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';

import 'models/workout_schedule_entry.dart';

class WorkoutScheduleStore {
  static const String storageKey = 'workoutSchedule';

  /// Test seam for simulating storage write failures.
  @visibleForTesting
  static Future<void> Function(String key, Object value)? writeOverride;

  static final List<WorkoutScheduleEntry> _entries = <WorkoutScheduleEntry>[];
  static bool _loaded = false;
  static Future<void>? _loading;
  static int _nextId = 1;
  static int _revision = 0;

  /// Bumped by [clear] so a load that started before a logout cannot commit
  /// the previous account's rows into the emptied store.
  static int _generation = 0;

  static List<WorkoutScheduleEntry> get entries =>
      List<WorkoutScheduleEntry>.unmodifiable(_entries);

  static int get nextId => _nextId;

  static int get revision => _revision;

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
        final parsed = <WorkoutScheduleEntry>[];
        for (final item in stored) {
          if (item is! Map) {
            continue;
          }
          try {
            parsed.add(
              WorkoutScheduleEntry.fromJson(Map<String, dynamic>.from(item)),
            );
          } catch (error) {
            AppLogger.error('WorkoutScheduleStore.load item', error);
          }
        }
        _entries
          ..clear()
          ..addAll(parsed);
      }
      _loaded = true;
    } catch (error) {
      AppLogger.error('WorkoutScheduleStore.load', error);
    } finally {
      if (generation == _generation) {
        _loading = null;
        _refreshNextId();
        _revision++;
      }
    }
  }

  static Future<void> add(WorkoutScheduleEntry entry) async {
    await load();
    final snapshot = List<WorkoutScheduleEntry>.of(_entries);
    final previousNextId = _nextId;
    _entries.add(entry);
    if (entry.id >= _nextId) {
      _nextId = entry.id + 1;
    }
    _revision++;
    try {
      await _persist();
    } catch (error) {
      _entries
        ..clear()
        ..addAll(snapshot);
      _nextId = previousNextId;
      _revision++;
      // `write` already put the failed payload in the container map.
      GetStorage().writeInMemory(
        storageKey,
        snapshot.map((entry) => entry.toJson()).toList(),
      );
      rethrow;
    }
  }

  static Future<void> update(WorkoutScheduleEntry entry) async {
    await load();
    final index = _entries.indexWhere((item) => item.id == entry.id);
    if (index == -1) {
      return;
    }
    final snapshot = List<WorkoutScheduleEntry>.of(_entries);
    final previousNextId = _nextId;
    _entries[index] = entry;
    _revision++;
    try {
      await _persist();
    } catch (error) {
      _entries
        ..clear()
        ..addAll(snapshot);
      _nextId = previousNextId;
      _revision++;
      // `write` already put the failed payload in the container map.
      GetStorage().writeInMemory(
        storageKey,
        snapshot.map((entry) => entry.toJson()).toList(),
      );
      rethrow;
    }
  }

  static Future<void> remove(int id) async {
    await load();
    final snapshot = List<WorkoutScheduleEntry>.of(_entries);
    final previousNextId = _nextId;
    _entries.removeWhere((entry) => entry.id == id);
    _revision++;
    try {
      await _persist();
    } catch (error) {
      _entries
        ..clear()
        ..addAll(snapshot);
      _nextId = previousNextId;
      _revision++;
      // `write` already put the failed payload in the container map.
      GetStorage().writeInMemory(
        storageKey,
        snapshot.map((entry) => entry.toJson()).toList(),
      );
      rethrow;
    }
  }

  static List<WorkoutScheduleEntry> byDate(DateTime date) {
    final matches = _entries.where((entry) {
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
    return matches;
  }

  static void clear() {
    _generation++;
    _entries.clear();
    _loaded = false;
    _loading = null;
    _nextId = 1;
    _revision++;
  }

  @visibleForTesting
  static void resetForTest() {
    clear();
    writeOverride = null;
  }

  static void _refreshNextId() {
    var highest = 0;
    for (final entry in _entries) {
      if (entry.id > highest) {
        highest = entry.id;
      }
    }
    _nextId = highest + 1;
  }

  static Future<void> _persist() async {
    final payload = _entries.map((entry) => entry.toJson()).toList();
    final override = writeOverride;
    try {
      if (override != null) {
        await override(storageKey, payload);
        return;
      }
      await GetStorage().write(storageKey, payload);
    } catch (error) {
      AppLogger.error('WorkoutScheduleStore._persist', error);
      rethrow;
    }
  }
}
