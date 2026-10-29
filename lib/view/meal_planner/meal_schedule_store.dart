import 'package:fitness_workout_app_1/core/utils/app_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';

import 'models/meal_schedule_entry.dart';

class MealScheduleStore {
  static const String storageKey = 'mealSchedule';

  /// Test seam for simulating storage write failures.
  @visibleForTesting
  static Future<void> Function(String key, Object value)? writeOverride;

  static final List<MealScheduleEntry> _entries = <MealScheduleEntry>[];
  static bool _loaded = false;
  static Future<void>? _loading;
  static int _nextId = 1;

  /// Bumped by [clear] so a load that started before a logout cannot commit
  /// the previous account's rows into the emptied store.
  static int _generation = 0;

  static List<MealScheduleEntry> get entries =>
      List<MealScheduleEntry>.unmodifiable(_entries);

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
        final parsed = <MealScheduleEntry>[];
        for (final item in stored) {
          if (item is! Map) {
            continue;
          }
          try {
            parsed.add(
              MealScheduleEntry.fromJson(Map<String, dynamic>.from(item)),
            );
          } catch (error) {
            AppLogger.error('MealScheduleStore.load item', error);
          }
        }
        _entries
          ..clear()
          ..addAll(parsed);
      }
      _loaded = true;
    } catch (error) {
      AppLogger.error('MealScheduleStore.load', error);
    } finally {
      if (generation == _generation) {
        _loading = null;
        _refreshNextId();
      }
    }
  }

  static Future<void> add(MealScheduleEntry entry) async {
    await load();
    final snapshot = List<MealScheduleEntry>.of(_entries);
    final previousNextId = _nextId;
    _entries.add(entry);
    if (entry.id >= _nextId) {
      _nextId = entry.id + 1;
    }
    try {
      await _persist();
    } catch (error) {
      _entries
        ..clear()
        ..addAll(snapshot);
      _nextId = previousNextId;
      // `write` already put the failed payload in the container map.
      GetStorage().writeInMemory(
        storageKey,
        snapshot.map((entry) => entry.toJson()).toList(),
      );
      rethrow;
    }
  }

  static Future<void> update(MealScheduleEntry entry) async {
    await load();
    final index = _entries.indexWhere((item) => item.id == entry.id);
    if (index == -1) {
      return;
    }
    final snapshot = List<MealScheduleEntry>.of(_entries);
    final previousNextId = _nextId;
    _entries[index] = entry;
    try {
      await _persist();
    } catch (error) {
      _entries
        ..clear()
        ..addAll(snapshot);
      _nextId = previousNextId;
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
    final snapshot = List<MealScheduleEntry>.of(_entries);
    final previousNextId = _nextId;
    _entries.removeWhere((entry) => entry.id == id);
    try {
      await _persist();
    } catch (error) {
      _entries
        ..clear()
        ..addAll(snapshot);
      _nextId = previousNextId;
      // `write` already put the failed payload in the container map.
      GetStorage().writeInMemory(
        storageKey,
        snapshot.map((entry) => entry.toJson()).toList(),
      );
      rethrow;
    }
  }

  static List<MealScheduleEntry> byDate(DateTime date) {
    final matches = _entries.where((entry) {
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
    return matches;
  }

  static List<MealScheduleEntry> byDateAndType(
    DateTime date,
    String mealType,
  ) {
    return byDate(date)
        .where(
          (entry) => entry.mealType.toLowerCase() == mealType.toLowerCase(),
        )
        .toList();
  }

  static void clear() {
    _generation++;
    _entries.clear();
    _loaded = false;
    _loading = null;
    _nextId = 1;
  }

  @visibleForTesting
  static void resetForTest() {
    clear();
    writeOverride = null;
  }

  static int _mealTypeRank(String mealType) {
    final index = MealScheduleEntry.mealTypes.indexOf(mealType);
    return index == -1 ? MealScheduleEntry.mealTypes.length : index;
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
      AppLogger.error('MealScheduleStore._persist', error);
      rethrow;
    }
  }
}
