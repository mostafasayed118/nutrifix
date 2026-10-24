import 'package:fitness_workout_app_1/core/utils/app_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';

/// Stores the "today target" the user sets from the activity tracker.
///
/// The value is the amount of workouts the user wants to finish in a day. It
/// is kept per calendar day, so a target set yesterday never silently
/// becomes today's goal.
class DailyTargetStore {
  DailyTargetStore._();

  static const String storageKey = 'dailyWorkoutTarget';
  static const int defaultTarget = 3;

  static final Map<String, int> _memory = <String, int>{};
  static bool _loaded = false;
  static bool _storageReady = false;

  static String _keyFor(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  /// Reads the persisted targets. Falls back to the in-memory copy when
  /// GetStorage is not available (for example inside widget tests).
  static Future<void> load() async {
    if (_loaded) {
      return;
    }
    try {
      await GetStorage.init();
      final stored = GetStorage().read(storageKey);
      if (stored is Map) {
        stored.forEach((key, value) {
          if (key is String && value is int) {
            _memory[key] = value;
          }
        });
      }
      _storageReady = true;
    } catch (error) {
      // GetStorage is unavailable: the in-memory copy stays authoritative.
      AppLogger.error('DailyTargetStore.load', error);
    }
    _loaded = true;
  }

  static int targetFor(DateTime date) =>
      _memory[_keyFor(date)] ?? defaultTarget;

  static void setTarget(DateTime date, int target) {
    _memory[_keyFor(date)] = target < 0 ? 0 : target;
    if (!_storageReady) {
      return;
    }
    try {
      GetStorage().write(storageKey, Map<String, int>.from(_memory));
    } catch (error) {
      AppLogger.error('DailyTargetStore.setTarget', error);
    }
  }

  static void clear() {
    _memory.clear();
    _loaded = false;
    _storageReady = false;
  }

  @visibleForTesting
  static void resetForTest() => clear();
}
