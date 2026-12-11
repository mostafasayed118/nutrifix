import 'dart:convert';

import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/storage/storage.dart';
import 'package:nutrifix/core/utils/app_logger.dart';

/// The store contract every local persistence implementation must
/// satisfy (Phase 2). It carries the semantics Phase 1 proved on
/// AppStorage:
///
/// - P30 strict collisions: adding an entry key that already exists and
///   updating or deleting a missing entry key fail with a [StateError];
///   nothing is overwritten, created, or silently skipped.
/// - P31 generation guard: [invalidate] marks every operation already
///   in flight as belonging to the previous account, so it cannot
///   commit after an account switch.
/// - P34 corrupted containers: a stored entry that is not valid JSON is
///   discarded and logged on read; the remaining valid entries are
///   returned.
///
/// Entries are JSON strings under a store key (the old AppStorage key),
/// ordered by entry key; zero-padded sequence keys keep list order.
abstract class LocalStore {
  int get generation;

  /// Bumps the generation. In-flight mutations captured the old value
  /// and will refuse to commit.
  void invalidate();

  Future<List<String>> readEntries(String storeKey);

  /// The store keys currently holding at least one entry. The
  /// read-switch boot load (and the account wipe) need the full set,
  /// including the dynamic per-day water keys.
  Future<List<String>> storeKeys();

  Future<void> addEntry(String storeKey, String entryKey, String jsonEntry);

  Future<void> updateEntry(
    String storeKey,
    String entryKey,
    String jsonEntry,
  );

  Future<void> deleteEntry(String storeKey, String entryKey);

  Stream<List<String>> watchEntries(String storeKey);

  Future<void> clearStore(String storeKey);

  /// One-time copy of legacy AppStorage data into this store. Returns
  /// `true` when the migration ran, `false` when it had already run.
  Future<bool> migrateLegacy(LegacyStoreSource source);

  Future<void> close();
}

/// Read side of the pre-Drift AppStorage data, for the one-time
/// migration. Implementations encode every entry as a JSON string (the
/// same strings [LocalStore] stores), oldest first, and return null
/// for a store that is absent or whose container is corrupted (the
/// unified P34 policy discards it empty).
abstract class LegacyStoreSource {
  Future<List<String>> storeKeys();

  Future<List<String>?> readEntries(String storeKey);
}

/// The store keys whose user data Phase 2 migrates, plus the dynamic
/// per-day water keys (`water_YYYY-MM-DD`).
const Set<String> kMigratedStoreKeys = <String>{
  'mealPlans',
  'workoutPlans',
  'medicines',
  'manualHealthEntries',
  'localProfile',
  'dailyWorkoutTarget',
  'localAuthUsers',
  'localAuthSession',
};

bool isMigratedStoreKey(String key) =>
    kMigratedStoreKeys.contains(key) || key.startsWith('water_');

/// [LegacyStoreSource] over the existing [Storage]. The medicine
/// reminders live in the raw half of AppStorage (a string list under
/// `medicines`), so that one key is special-cased; every other key is
/// read through the JSON half and encoded back to JSON strings.
class AppStorageLegacySource implements LegacyStoreSource {
  AppStorageLegacySource({Storage? storage})
      : _storage = storage ?? AppStorage();

  final Storage _storage;

  @override
  Future<List<String>> storeKeys() async {
    await _storage.ensureReady();
    return _storage.getKeys().where(isMigratedStoreKey).toList();
  }

  @override
  Future<List<String>?> readEntries(String storeKey) async {
    await _storage.ensureReady();
    if (storeKey == 'medicines') {
      final raw = _storage.getRaw(storeKey);
      if (raw == null) {
        return null;
      }
      if (raw is! List) {
        AppLogger.error(
          'AppStorageLegacySource.medicines',
          'Discarding corrupted medicines container '
              '(${raw.runtimeType}); nothing to migrate.',
        );
        return null;
      }
      return raw.whereType<String>().toList();
    }
    final stored = _storage.read<Object?>(storeKey);
    if (stored == null) {
      return null;
    }
    if (stored is List) {
      return stored.map(jsonEncode).toList();
    }
    if (stored is Map) {
      return <String>[jsonEncode(stored)];
    }
    if (stored is num || stored is bool || stored is String) {
      // Scalar containers (per-day water counts, the local-auth
      // session email) migrate as one JSON entry, like the maps.
      return <String>[jsonEncode(stored)];
    }
    AppLogger.error(
      'AppStorageLegacySource.$storeKey',
      'Discarding corrupted container (${stored.runtimeType}); '
          'nothing to migrate.',
    );
    return null;
  }
}
