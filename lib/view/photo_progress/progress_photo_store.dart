import 'package:fitness_workout_app_1/core/utils/app_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';

import 'models/progress_photo.dart';

class ProgressPhotoStore {
  static const String storageKey = 'progressPhotos';

  /// Test seam for simulating storage write failures.
  @visibleForTesting
  static Future<void> Function(String key, Object value)? writeOverride;

  static final List<ProgressPhoto> _photos = <ProgressPhoto>[];
  static bool _loaded = false;
  static Future<void>? _loading;
  static int _nextId = 1;

  /// Bumped by [clear] so a load that started before a logout cannot commit
  /// the previous account's rows into the emptied store.
  static int _generation = 0;

  static List<ProgressPhoto> get photos =>
      List<ProgressPhoto>.unmodifiable(_photos);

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
        final parsed = <ProgressPhoto>[];
        for (final item in stored) {
          if (item is! Map) {
            continue;
          }
          try {
            parsed.add(
              ProgressPhoto.fromJson(Map<String, dynamic>.from(item)),
            );
          } catch (error) {
            AppLogger.error('ProgressPhotoStore.load item', error);
          }
        }
        _photos
          ..clear()
          ..addAll(parsed);
      }
      _loaded = true;
    } catch (error) {
      AppLogger.error('ProgressPhotoStore.load', error);
    } finally {
      if (generation == _generation) {
        _loading = null;
        _refreshNextId();
      }
    }
  }

  static Future<void> add(ProgressPhoto photo) async {
    await load();
    final snapshot = List<ProgressPhoto>.of(_photos);
    final previousNextId = _nextId;
    _photos.add(photo);
    if (photo.id >= _nextId) {
      _nextId = photo.id + 1;
    }
    try {
      await _persist();
    } catch (error) {
      _photos
        ..clear()
        ..addAll(snapshot);
      _nextId = previousNextId;
      // `write` already put the failed payload in the container map.
      GetStorage().writeInMemory(
        storageKey,
        snapshot.map((photo) => photo.toJson()).toList(),
      );
      rethrow;
    }
  }

  static Future<void> remove(int id) async {
    await load();
    final snapshot = List<ProgressPhoto>.of(_photos);
    final previousNextId = _nextId;
    _photos.removeWhere((photo) => photo.id == id);
    try {
      await _persist();
    } catch (error) {
      _photos
        ..clear()
        ..addAll(snapshot);
      _nextId = previousNextId;
      // `write` already put the failed payload in the container map.
      GetStorage().writeInMemory(
        storageKey,
        snapshot.map((photo) => photo.toJson()).toList(),
      );
      rethrow;
    }
  }

  static void clear() {
    _generation++;
    _photos.clear();
    _loaded = false;
    _loading = null;
    _nextId = 1;
  }

  @visibleForTesting
  static void resetForTest() {
    clear();
    writeOverride = null;
  }

  static void _refreshNextId() {
    var highest = 0;
    for (final photo in _photos) {
      if (photo.id > highest) {
        highest = photo.id;
      }
    }
    _nextId = highest + 1;
  }

  static Future<void> _persist() async {
    final payload = _photos.map((photo) => photo.toJson()).toList();
    final override = writeOverride;
    try {
      if (override != null) {
        await override(storageKey, payload);
        return;
      }
      await GetStorage().write(storageKey, payload);
    } catch (error) {
      AppLogger.error('ProgressPhotoStore._persist', error);
      rethrow;
    }
  }
}
