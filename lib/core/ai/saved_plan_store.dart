import 'package:nutrifix/core/storage/drift_storage.dart';
import 'package:nutrifix/core/storage/storage.dart';

import 'package:nutrifix/core/utils/app_logger.dart';

/// The saved plans of one pipeline, persisted under a single storage key.
///
/// Only `title` and `description` are persisted. The subtitle is derived from
/// the active locale when a plan is read, so a plan saved in one language is
/// not frozen in that language forever.
class SavedPlanStore {
  SavedPlanStore({
    required this.storageKey,
    Storage? storage,
    Future<void> Function(String key, Object value)? write,
  })  : _storage = storage ?? DriftStorage.forApp(),
        _write = write;

  final String storageKey;

  final Storage _storage;
  final Future<void> Function(String key, Object value)? _write;

  /// Test seam consulted on every write, mirroring
  /// `SnapshotEntryStore.writeOverride`, so a single shared instance can
  /// still have its write behavior swapped mid-test.
  Future<void> Function(String key, Object value)? writeOverride;

  /// Bumped by [invalidate] on an account switch. Operations capture this
  /// at start; a captured value that no longer matches must not commit.
  int _generation = 0;

  int get generation => _generation;

  /// Marks every operation already in flight as belonging to the previous
  /// account, so it cannot commit into the new one.
  void invalidate() {
    _generation++;
  }

  /// Every readable entry, oldest first. Malformed entries are skipped.
  List<Map<String, dynamic>> read() {
    final List<dynamic> raw;
    try {
      raw = List<dynamic>.of(_storage.read<List>(storageKey) ?? const []);
    } catch (error) {
      AppLogger.error('SavedPlanStore.storage', error);
      return <Map<String, dynamic>>[];
    }
    final entries = <Map<String, dynamic>>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final title = item['title'];
      final description = item['description'];
      if (title is! String ||
          description is! String ||
          title.trim().isEmpty ||
          description.trim().isEmpty) {
        continue;
      }
      entries.add(<String, dynamic>{
        'title': title,
        'description': description,
      });
    }
    return entries;
  }

  bool contains({required String title, required String description}) {
    return read().any(
      (entry) => entry['title'] == title && entry['description'] == description,
    );
  }

  Future<void> save({
    required String title,
    required String description,
  }) async {
    final generation = _generation;
    await _storage.ensureReady();
    _throwIfStale(generation);
    final previous = read();
    await _commit(
      <Map<String, dynamic>>[
        ...previous,
        <String, dynamic>{'title': title, 'description': description},
      ],
      previous,
      generation,
    );
  }

  Future<void> deleteAt(int index) async {
    final generation = _generation;
    await _storage.ensureReady();
    _throwIfStale(generation);
    final previous = read();
    await _commit(
      <Map<String, dynamic>>[...previous]..removeAt(index),
      previous,
      generation,
    );
  }

  /// Replaces the whole container with [plans] (Phase 5 remote adopt).
  /// Entries without a non-empty string title/description are skipped,
  /// exactly like [read] filters them, and the generation guard (P31)
  /// applies: an adopt that started before an account switch cannot
  /// commit into the new account.
  Future<void> replaceAll(List<Map<String, dynamic>> plans) async {
    final generation = _generation;
    await _storage.ensureReady();
    _throwIfStale(generation);
    final previous = read();
    final next = <Map<String, dynamic>>[];
    for (final plan in plans) {
      final title = plan['title'];
      final description = plan['description'];
      if (title is! String ||
          description is! String ||
          title.trim().isEmpty ||
          description.trim().isEmpty) {
        continue;
      }
      next.add(<String, dynamic>{
        'title': title,
        'description': description,
      });
    }
    await _commit(next, previous, generation);
  }

  /// Generation guard (P31): an operation that started before an account
  /// switch must not commit into the new account.
  void _throwIfStale(int generation) {
    if (generation != _generation) {
      throw StateError(
        'SavedPlanStore($storageKey): operation started before an '
        'account switch cannot commit after it.',
      );
    }
  }

  /// Writes [next] and restores [previous] in memory when the write fails, so
  /// a failed save/delete never looks successful to the next [read]. The
  /// restore is skipped when the account switched during the write: the
  /// new account owns the container now.
  Future<void> _commit(
    List<Map<String, dynamic>> next,
    List<Map<String, dynamic>> previous,
    int generation,
  ) async {
    try {
      await _writePlans(next);
    } catch (error) {
      if (generation == _generation) {
        _storage.writeInMemory(storageKey, previous);
      }
      rethrow;
    }
  }

  Future<void> _writePlans(List<Map<String, dynamic>> plans) {
    final write = writeOverride ?? _write;
    if (write != null) {
      return write(storageKey, plans);
    }
    return _storage.write(storageKey, plans);
  }
}
