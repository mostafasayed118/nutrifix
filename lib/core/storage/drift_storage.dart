import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/storage/database/app_database.dart';
import 'package:nutrifix/core/storage/drift_local_store.dart';
import 'package:nutrifix/core/storage/local_store.dart';
import 'package:nutrifix/core/storage/storage.dart';
import 'package:nutrifix/core/utils/app_logger.dart';

/// The [Storage] seam backed by Drift for the migrated stores
/// (Phase A read-switch).
///
/// The facades keep their synchronous read APIs (plans, profile,
/// manual health, water, medicines, local auth), so this class keeps
/// an in-memory cache of the migrated containers: [ensureReady]
/// loads them from the [LocalStore] (Drift) once, reads serve the
/// cache, and writes update the cache immediately and persist to
/// Drift through the same [LocalStore] contract. After a successful
/// load the cache is authoritative: an AppStorage value that
/// disagrees with Drift is never consulted again for a migrated key.
///
/// Keys outside the Phase 2 migration set delegate straight to the
/// legacy [AppStorage] (theme, locale, AI consent, snapshot schedule
/// stores, and the other device preferences), so their behaviour is
/// unchanged. If the Drift database cannot be opened at all (for
/// example a widget test without a database), the load fails logged
/// and reads/writes fall back to the legacy store rather than losing
/// the user's data; on a device the database opens normally.
///
/// Encoded shapes mirror Phase 2 exactly: list stores (meal and
/// workout plans) keep one JSON entry per item, single-container
/// stores (profile, manual health, daily target, local-auth users
/// and session, per-day water) keep one JSON entry holding the whole
/// container, and medicines keep their raw JSON strings verbatim.
class DriftStorage implements Storage {
  DriftStorage({required LocalStore localStore, required Storage legacy})
      : _localStore = localStore,
        _legacy = legacy;

  /// The process-wide instance every facade defaults to.
  factory DriftStorage.forApp() => _app ??= DriftStorage(
        localStore: DriftLocalStore(AppDatabase.forApp()),
        legacy: AppStorage(),
      );

  static DriftStorage? _app;

  /// Test seam: installs [storage] as the instance [DriftStorage.forApp]
  /// returns, so facades with a hard-coded default can run on an
  /// in-memory Drift database.
  static void installForTesting(DriftStorage storage) => _app = storage;

  /// Drops the process-wide instance and its cache.
  @visibleForTesting
  static void resetForTests() => _app = null;

  final LocalStore _localStore;
  final Storage _legacy;

  /// Containers whose stored shape is a list of entries.
  static const Set<String> _listStoreKeys = <String>{
    'mealPlans',
    'workoutPlans',
  };

  static const String _medicinesKey = 'medicines';

  final Map<String, Object?> _cache = <String, Object?>{};

  /// Migrated writes staged before the Drift load finished. A
  /// synchronous read right after an unawaited write (the BMI
  /// calculator persisting the profile) must already see the new
  /// value, exactly like AppStorage's memory-first write.
  final Map<String, Object?> _pending = <String, Object?>{};
  Future<void>? _flush;

  bool _loaded = false;
  bool _loadFailed = false;

  bool _useDrift(String key) => _loaded && isMigratedStoreKey(key);

  @override
  bool get isReady => _loaded || _legacy.isReady;

  @override
  Future<bool> ensureReady() async {
    final legacyReady = await _legacy.ensureReady();
    if (_loaded || _loadFailed) {
      return _loaded || legacyReady;
    }
    try {
      for (final key in await _localStore.storeKeys()) {
        final entries = await _localStore.readEntries(key);
        if (entries.isEmpty) {
          continue;
        }
        _cache[key] = _decode(key, entries);
      }
      _loaded = true;
    } catch (error) {
      // Degraded mode (see the class doc): logged once, then the
      // legacy store keeps serving instead of losing the data.
      _loadFailed = true;
      AppLogger.error('DriftStorage.ensureReady', error);
    }
    return _loaded || legacyReady;
  }

  @override
  T? read<T>(String key) {
    if (isMigratedStoreKey(key) && _pending.containsKey(key)) {
      return _pending[key] as T?;
    }
    if (_useDrift(key)) {
      final value = _cache[key];
      return value as T?;
    }
    return _legacy.read<T>(key);
  }

  @override
  Future<void> write(String key, Object? value) async {
    if (isMigratedStoreKey(key)) {
      if (_loaded) {
        // Cache first, persist after, like AppStorage: a failed
        // persist leaves the new value readable until the facade's
        // rollback (`writeInMemory`) restores the previous one.
        _cache[key] = value;
        await _replace(key, _encode(key, value));
        return;
      }
      if (!_loadFailed) {
        // Stage synchronously so a read issued right after this call
        // (before the returned future completes) sees the new value;
        // the persist happens once the Drift load settles.
        _pending[key] = value;
        _cache[key] = value;
        await _flushPending();
        return;
      }
    }
    return _legacy.write(key, value);
  }

  /// Persists every staged migrated write: to Drift when the load
  /// succeeded, to the legacy store when it did not.
  Future<void> _flushPending() async {
    if (_flush != null) {
      await _flush;
      return;
    }
    final flush = () async {
      await ensureReady();
      while (_pending.isNotEmpty) {
        final pending = Map<String, Object?>.of(_pending);
        _pending.clear();
        for (final entry in pending.entries) {
          _cache[entry.key] = entry.value;
          if (_loaded) {
            await _replace(entry.key, _encode(entry.key, entry.value));
          } else if (entry.key == _medicinesKey) {
            await _legacy.setRaw(entry.key, entry.value);
          } else {
            await _legacy.write(entry.key, entry.value);
          }
        }
      }
    }();
    _flush = flush;
    try {
      await flush;
    } finally {
      _flush = null;
    }
  }

  @override
  void writeInMemory(String key, Object? value) {
    if (_useDrift(key)) {
      _cache[key] = value;
      return;
    }
    if (isMigratedStoreKey(key) && !_loadFailed) {
      // Rollback of a staged write: the restored value is what the
      // pending flush must persist.
      _pending[key] = value;
      _cache[key] = value;
      return;
    }
    _legacy.writeInMemory(key, value);
  }

  @override
  Future<void> remove(String key) async {
    if (isMigratedStoreKey(key)) {
      _pending.remove(key);
      if (!_loaded) {
        await ensureReady();
      }
      if (_loaded) {
        _cache.remove(key);
        await _localStore.clearStore(key);
        await _removeLegacyQuietly(key);
        return;
      }
    }
    return _legacy.remove(key);
  }

  @override
  Future<void> erase() async {
    _cache.clear();
    if (_loaded) {
      try {
        for (final key in await _localStore.storeKeys()) {
          await _localStore.clearStore(key);
        }
      } catch (error) {
        AppLogger.error('DriftStorage.erase', error);
      }
    }
    await _legacy.erase();
  }

  @override
  Iterable<String> getKeys() sync* {
    final seen = <String>{};
    for (final key in _legacy.getKeys()) {
      if (seen.add(key)) {
        yield key;
      }
    }
    for (final key in _cache.keys) {
      if (seen.add(key)) {
        yield key;
      }
    }
  }

  @override
  Object? getRaw(String key) {
    if (key == _medicinesKey && _pending.containsKey(key)) {
      final pending = _pending[key];
      return pending is List<String> ? List<String>.of(pending) : pending;
    }
    if (key == _medicinesKey && _loaded) {
      final value = _cache[key];
      return value is List<String> ? List<String>.of(value) : value;
    }
    return _legacy.getRaw(key);
  }

  @override
  Future<bool> setRaw(String key, Object? value) async {
    if (key == _medicinesKey) {
      if (!_loaded) {
        await ensureReady();
      }
      if (_loaded) {
        final entries =
            (value as List).map((entry) => entry.toString()).toList();
        _cache[key] = entries;
        try {
          await _replace(key, entries);
        } catch (error) {
          AppLogger.error('DriftStorage.setRaw($key)', error);
          return false;
        }
        await _removeLegacyRawQuietly(key);
        return true;
      }
    }
    return _legacy.setRaw(key, value);
  }

  @override
  Future<bool> containsRaw(String key) async {
    if (key == _medicinesKey && _loaded) {
      return _cache.containsKey(key);
    }
    return _legacy.containsRaw(key);
  }

  @override
  Future<bool> removeRaw(String key) async {
    if (key == _medicinesKey) {
      if (!_loaded) {
        await ensureReady();
      }
      if (_loaded) {
        _cache.remove(key);
        await _localStore.clearStore(key);
        await _removeLegacyRawQuietly(key);
        return true;
      }
    }
    return _legacy.removeRaw(key);
  }

  /// Replaces one migrated container in Drift through the
  /// [LocalStore] contract (clear + zero-padded adds, so list order
  /// survives the lexical entry-key ordering).
  Future<void> _replace(String key, List<String> entries) async {
    await _localStore.clearStore(key);
    for (var i = 0; i < entries.length; i++) {
      await _localStore.addEntry(
        key,
        (i + 1).toString().padLeft(8, '0'),
        entries[i],
      );
    }
  }

  List<String> _encode(String key, Object? value) {
    if (key == _medicinesKey && value is List) {
      return value.map((entry) => entry.toString()).toList();
    }
    if (_listStoreKeys.contains(key) && value is List) {
      return value.map(jsonEncode).toList();
    }
    return <String>[jsonEncode(value)];
  }

  Object? _decode(String key, List<String> entries) {
    if (key == _medicinesKey) {
      return List<String>.of(entries);
    }
    try {
      if (_listStoreKeys.contains(key)) {
        return entries.map(jsonDecode).toList();
      }
      return jsonDecode(entries.first);
    } catch (error) {
      AppLogger.error('DriftStorage._decode($key)', error);
      return null;
    }
  }

  /// Post-migration cleanup of the stale legacy copy. Best-effort:
  /// Drift already holds (or no longer holds) the data, so a legacy
  /// cleanup failure must not fail the caller's operation.
  Future<void> _removeLegacyQuietly(String key) async {
    try {
      await _legacy.remove(key);
    } catch (error) {
      AppLogger.error('DriftStorage.removeLegacy($key)', error);
    }
  }

  Future<void> _removeLegacyRawQuietly(String key) async {
    try {
      await _legacy.removeRaw(key);
    } catch (error) {
      AppLogger.error('DriftStorage.removeLegacyRaw($key)', error);
    }
  }
}
