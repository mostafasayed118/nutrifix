import 'package:nutrifix/core/storage/app_storage.dart';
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
  })  : _storage = storage ?? AppStorage(),
        _write = write;

  final String storageKey;

  final Storage _storage;
  final Future<void> Function(String key, Object value)? _write;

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
  }) {
    final previous = read();
    return _commit(
      <Map<String, dynamic>>[
        ...previous,
        <String, dynamic>{'title': title, 'description': description},
      ],
      previous,
    );
  }

  Future<void> deleteAt(int index) {
    final previous = read();
    return _commit(
      <Map<String, dynamic>>[...previous]..removeAt(index),
      previous,
    );
  }

  /// Writes [next] and restores [previous] in memory when the write fails, so
  /// a failed save/delete never looks successful to the next [read].
  Future<void> _commit(
    List<Map<String, dynamic>> next,
    List<Map<String, dynamic>> previous,
  ) async {
    try {
      await _writePlans(next);
    } catch (error) {
      _storage.writeInMemory(storageKey, previous);
      rethrow;
    }
  }

  Future<void> _writePlans(List<Map<String, dynamic>> plans) {
    final write = _write;
    if (write != null) {
      return write(storageKey, plans);
    }
    return _storage.write(storageKey, plans);
  }
}
