import 'dart:async';

import 'package:fitness_workout_app_1/core/utils/app_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';

import 'models/meal_schedule_entry.dart';

class MealScheduleStore {
  static const String storageKey = 'mealSchedule';

  static final List<MealScheduleEntry> _entries = <MealScheduleEntry>[];
  static bool _storageReady = false;
  static bool _loaded = false;
  static Future<void>? _loading;
  static int _nextId = 1;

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
    try {
      await GetStorage.init();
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
      _storageReady = true;
      _loaded = true;
    } catch (error) {
      _storageReady = false;
      AppLogger.error('MealScheduleStore.load', error);
    } finally {
      _loading = null;
      _refreshNextId();
    }
  }

  static void add(MealScheduleEntry entry) {
    _entries.add(entry);
    if (entry.id >= _nextId) {
      _nextId = entry.id + 1;
    }
    unawaited(_persist());
  }

  static void update(MealScheduleEntry entry) {
    final index = _entries.indexWhere((item) => item.id == entry.id);
    if (index == -1) {
      return;
    }
    _entries[index] = entry;
    unawaited(_persist());
  }

  static void remove(int id) {
    _entries.removeWhere((entry) => entry.id == id);
    unawaited(_persist());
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
    _entries.clear();
    _storageReady = false;
    _loaded = false;
    _nextId = 1;
  }

  @visibleForTesting
  static void resetForTest() => clear();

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
    if (!_storageReady) {
      return;
    }
    try {
      await GetStorage().write(
        storageKey,
        _entries.map((entry) => entry.toJson()).toList(),
      );
    } catch (error) {
      AppLogger.error('MealScheduleStore._persist', error);
    }
  }
}
