import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:nutrifix/core/storage/database/app_database.dart';
import 'package:nutrifix/core/storage/local_store.dart';
import 'package:nutrifix/core/utils/app_logger.dart';

/// The Drift (SQLite) implementation of [LocalStore] (Phase 2).
///
/// Every mutation captures [generation] first and re-checks it after
/// yielding, so an operation started before [invalidate] (an account
/// switch) cannot commit after it: the P31 guard Phase 1 proved on
/// AppStorage, re-proved here on Drift.
class DriftLocalStore implements LocalStore {
  DriftLocalStore(this._database);

  final AppDatabase _database;

  int _generation = 0;

  @override
  int get generation => _generation;

  @override
  void invalidate() {
    _generation++;
  }

  void _throwIfStale(int generation, String storeKey) {
    if (generation != _generation) {
      throw StateError(
        'DriftLocalStore($storeKey): operation started before an '
        'account switch cannot commit after it.',
      );
    }
  }

  /// Yields so a synchronous [invalidate] issued right after the call
  /// (the account-switch path) is observed before the commit check.
  Future<void> _settle() => Future<void>.value();

  SimpleSelectStatement<$UserEntriesTable, UserEntry> _entriesFor(
    String storeKey,
  ) {
    return _database.select(_database.userEntries)
      ..where((t) => t.storeKey.equals(storeKey))
      ..orderBy([(t) => OrderingTerm.asc(t.entryKey)]);
  }

  List<String> _validJson(
    List<UserEntry> rows,
    String storeKey, {
    bool logCorrupt = true,
  }) {
    final entries = <String>[];
    for (final row in rows) {
      try {
        jsonDecode(row.dataJson);
        entries.add(row.dataJson);
      } catch (error) {
        // P34: discard the corrupted entry, keep the valid ones.
        if (logCorrupt) {
          AppLogger.error(
            'DriftLocalStore.readEntries($storeKey)',
            'Discarding corrupted entry ${row.entryKey}: $error',
          );
        }
      }
    }
    return entries;
  }

  @override
  Future<List<String>> readEntries(String storeKey) async {
    final rows = await _entriesFor(storeKey).get();
    return _validJson(rows, storeKey);
  }

  @override
  Future<List<String>> storeKeys() async {
    final rows = await _database
        .customSelect(
          'SELECT DISTINCT store_key FROM user_entries ORDER BY store_key',
        )
        .get();
    return rows.map((row) => row.data['store_key'] as String).toList();
  }

  @override
  Future<void> addEntry(
    String storeKey,
    String entryKey,
    String jsonEntry,
  ) async {
    final generation = _generation;
    await _settle();
    _throwIfStale(generation, storeKey);
    // P30: a duplicate key fails loudly and overwrites nothing.
    final existing = await (_database.select(_database.userEntries)
          ..where(
            (t) => t.storeKey.equals(storeKey) & t.entryKey.equals(entryKey),
          ))
        .getSingleOrNull();
    if (existing != null) {
      throw StateError('DriftLocalStore($storeKey): entry $entryKey '
          'already exists; add cannot overwrite it.');
    }
    await _database.into(_database.userEntries).insert(
          UserEntriesCompanion.insert(
            storeKey: storeKey,
            entryKey: entryKey,
            dataJson: jsonEntry,
            updatedAt: DateTime.now(),
          ),
        );
  }

  @override
  Future<void> updateEntry(
    String storeKey,
    String entryKey,
    String jsonEntry,
  ) async {
    final generation = _generation;
    await _settle();
    _throwIfStale(generation, storeKey);
    // P30: updating a missing entry fails loudly and creates nothing.
    final affected = await (_database.update(_database.userEntries)
          ..where(
            (t) => t.storeKey.equals(storeKey) & t.entryKey.equals(entryKey),
          ))
        .write(
      UserEntriesCompanion(
        dataJson: Value(jsonEntry),
        updatedAt: Value(DateTime.now()),
      ),
    );
    if (affected == 0) {
      throw StateError('DriftLocalStore($storeKey): entry $entryKey '
          'does not exist; update cannot create it.');
    }
  }

  @override
  Future<void> deleteEntry(String storeKey, String entryKey) async {
    final generation = _generation;
    await _settle();
    _throwIfStale(generation, storeKey);
    // P30: deleting a missing entry fails loudly instead of no-oping.
    final affected = await (_database.delete(_database.userEntries)
          ..where(
            (t) => t.storeKey.equals(storeKey) & t.entryKey.equals(entryKey),
          ))
        .go();
    if (affected == 0) {
      throw StateError('DriftLocalStore($storeKey): entry $entryKey '
          'does not exist; delete cannot remove it.');
    }
  }

  @override
  Stream<List<String>> watchEntries(String storeKey) {
    return _entriesFor(storeKey).watch().map(
          (rows) => _validJson(rows, storeKey, logCorrupt: false),
        );
  }

  @override
  Future<void> clearStore(String storeKey) async {
    await (_database.delete(_database.userEntries)
          ..where((t) => t.storeKey.equals(storeKey)))
        .go();
  }

  @override
  Future<bool> migrateLegacy(LegacyStoreSource source) async {
    const flagKey = 'legacyMigrationDone';
    final flag = await (_database.select(_database.metaEntries)
          ..where((t) => t.key.equals(flagKey)))
        .getSingleOrNull();
    if (flag != null) {
      return false;
    }

    // Read everything first so the copy itself is one transaction.
    final pending = <String, List<String>>{};
    for (final storeKey in await source.storeKeys()) {
      final entries = await source.readEntries(storeKey);
      if (entries != null) {
        pending[storeKey] = entries;
      }
    }

    await _database.transaction(() async {
      for (final entry in pending.entries) {
        for (var i = 0; i < entry.value.length; i++) {
          final jsonEntry = entry.value[i];
          try {
            jsonDecode(jsonEntry);
          } catch (error) {
            AppLogger.error(
              'DriftLocalStore.migrate(${entry.key})',
              'Discarding corrupted legacy entry at index $i: $error',
            );
            continue;
          }
          await _database.into(_database.userEntries).insert(
                UserEntriesCompanion.insert(
                  storeKey: entry.key,
                  entryKey: (i + 1).toString().padLeft(8, '0'),
                  dataJson: jsonEntry,
                  updatedAt: DateTime.now(),
                ),
                mode: InsertMode.insertOrIgnore,
              );
        }
      }
      await _database.into(_database.metaEntries).insert(
            MetaEntriesCompanion.insert(key: flagKey, value: '1'),
            mode: InsertMode.insertOrIgnore,
          );
    });
    return true;
  }

  @override
  Future<void> close() => _database.close();
}
