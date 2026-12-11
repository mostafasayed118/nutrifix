import 'package:nutrifix/core/storage/drift_storage.dart';
import 'package:nutrifix/core/storage/storage.dart';
import 'package:nutrifix/core/utils/app_logger.dart';

/// Local manual health measurements keyed by calendar date.
///
/// A later automatic source (for example Health Connect) must not silently
/// overwrite these values. Every write records `source: manual`, so a future
/// migration can decide how automatic and manual values are merged.
class ManualHealthStore {
  ManualHealthStore({Storage? storage})
      : _storage = storage ?? DriftStorage.forApp();

  static const String key = 'manualHealthEntries';
  static const String sourceManual = 'manual';
  static const String stepsField = 'steps';
  static const String heartRateField = 'heartRate';

  final Storage _storage;

  static String dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> _all() {
    final Object? stored = _storage.read<Object?>(key);
    if (stored != null && stored is! Map) {
      // Unified corrupted-container policy (P34): discard, log, and
      // start empty.
      AppLogger.error(
        'ManualHealthStore.storage',
        'Discarding corrupted manual health container '
            '(${stored.runtimeType}); starting empty.',
      );
      return <String, dynamic>{};
    }
    return stored is Map
        ? Map<String, dynamic>.from(stored)
        : <String, dynamic>{};
  }

  Map<String, dynamic>? entryFor(DateTime date) {
    final value = _all()[dateKey(date)];
    return value is Map ? Map<String, dynamic>.from(value) : null;
  }

  int? stepsFor(DateTime date) => _intValue(date, stepsField);

  int? heartRateFor(DateTime date) => _intValue(date, heartRateField);

  int? _intValue(DateTime date, String field) {
    final value = entryFor(date)?[field];
    return value is int ? value : null;
  }

  Future<void> saveSteps(int value, DateTime date) =>
      _write(date, stepsField, value);

  Future<void> saveHeartRate(int value, DateTime date) =>
      _write(date, heartRateField, value);

  Future<void> _write(DateTime date, String field, int value) async {
    final all = _all();
    final entryKey = dateKey(date);
    final storedEntry = all[entryKey];
    final entry = storedEntry is Map
        ? Map<String, dynamic>.from(storedEntry)
        : <String, dynamic>{};
    entry[field] = value;
    entry['source'] = sourceManual;
    entry['updatedAt'] = DateTime.now().toIso8601String();
    all[entryKey] = entry;
    await _storage.write(key, all);
  }
}
