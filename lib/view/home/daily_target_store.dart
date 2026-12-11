import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:nutrifix/core/storage/drift_storage.dart';
import 'package:nutrifix/core/utils/app_logger.dart';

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
  /// AppStorage is not available (for example inside widget tests).
  static Future<void> load() async {
    if (_loaded) {
      return;
    }
    try {
      await DriftStorage.forApp().ensureReady();
      final stored = DriftStorage.forApp().read(storageKey);
      if (stored != null && stored is! Map) {
        // Unified corrupted-container policy (P34): discard, log, and
        // start empty.
        AppLogger.error(
          'DailyTargetStore.load container',
          'Discarding corrupted daily target container '
              '(${stored.runtimeType}); starting empty.',
        );
      }
      if (stored is Map) {
        stored.forEach((key, value) {
          if (key is String && value is int) {
            _memory[key] = value;
          }
        });
      }
      _storageReady = true;
    } catch (error) {
      // AppStorage is unavailable: the in-memory copy stays authoritative.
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
    // `write` reports a failed persist on its future; an unawaited call would
    // leave that error unhandled, past this scope.
    unawaited(
      DriftStorage.forApp()
          .write(storageKey, Map<String, int>.from(_memory))
          .catchError((Object error) {
        AppLogger.error('DailyTargetStore.setTarget', error);
      }),
    );
  }

  static void clear() {
    _memory.clear();
    _loaded = false;
    _storageReady = false;
  }

  @visibleForTesting
  static void resetForTest() => clear();
}
