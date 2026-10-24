import 'package:fitness_workout_app_1/core/utils/app_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';

import 'models/workout_schedule_entry.dart';

class WorkoutScheduleStore {
  static const String storageKey = 'workoutSchedule';

  static final List<WorkoutScheduleEntry> _entries = <WorkoutScheduleEntry>[];
  static bool _storageReady = false;
  static bool _loaded = false;
  static int _nextId = 1;
  static int _revision = 0;

  static List<WorkoutScheduleEntry> get entries =>
      List<WorkoutScheduleEntry>.unmodifiable(_entries);

  static int get nextId => _nextId;

  static int get revision => _revision;

  static Future<void> load() async {
    if (_loaded) {
      return;
    }
    _loaded = true;
    try {
      await GetStorage.init();
      final stored = GetStorage().read(storageKey);
      if (stored is List) {
        final parsed = <WorkoutScheduleEntry>[];
        for (final item in stored) {
          if (item is Map) {
            parsed.add(
              WorkoutScheduleEntry.fromJson(Map<String, dynamic>.from(item)),
            );
          }
        }
        _entries
          ..clear()
          ..addAll(parsed);
      }
      _storageReady = true;
    } catch (_) {
      _storageReady = false;
    }
    _refreshNextId();
    _revision++;
  }

  static void add(WorkoutScheduleEntry entry) {
    _entries.add(entry);
    if (entry.id >= _nextId) {
      _nextId = entry.id + 1;
    }
    _revision++;
    _persist();
  }

  static void update(WorkoutScheduleEntry entry) {
    final index = _entries.indexWhere((item) => item.id == entry.id);
    if (index == -1) {
      return;
    }
    _entries[index] = entry;
    _revision++;
    _persist();
  }

  static void remove(int id) {
    _entries.removeWhere((entry) => entry.id == id);
    _revision++;
    _persist();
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
    _entries.clear();
    _storageReady = false;
    _loaded = false;
    _nextId = 1;
    _revision++;
  }

  @visibleForTesting
  static void resetForTest() => clear();

  static void _refreshNextId() {
    var highest = 0;
    for (final entry in _entries) {
      if (entry.id > highest) {
        highest = entry.id;
      }
    }
    _nextId = highest + 1;
  }

  static void _persist() {
    if (!_storageReady) {
      return;
    }
    try {
      GetStorage().write(
        storageKey,
        _entries.map((entry) => entry.toJson()).toList(),
      );
    } catch (error) {
      AppLogger.error('WorkoutScheduleStore._persist', error);
    }
  }
}
