import 'dart:async';

import 'package:fitness_workout_app_1/core/utils/app_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';

import 'models/progress_photo.dart';

class ProgressPhotoStore {
  static const String storageKey = 'progressPhotos';

  static final List<ProgressPhoto> _photos = <ProgressPhoto>[];
  static bool _storageReady = false;
  static bool _loaded = false;
  static Future<void>? _loading;
  static int _nextId = 1;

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
    try {
      await GetStorage.init();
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
      _storageReady = true;
      _loaded = true;
    } catch (error) {
      _storageReady = false;
      AppLogger.error('ProgressPhotoStore.load', error);
    } finally {
      _loading = null;
      _refreshNextId();
    }
  }

  static void add(ProgressPhoto photo) {
    _photos.add(photo);
    if (photo.id >= _nextId) {
      _nextId = photo.id + 1;
    }
    unawaited(_persist());
  }

  static void remove(int id) {
    _photos.removeWhere((photo) => photo.id == id);
    unawaited(_persist());
  }

  static void clear() {
    _photos.clear();
    _storageReady = false;
    _loaded = false;
    _nextId = 1;
  }

  @visibleForTesting
  static void resetForTest() => clear();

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
    if (!_storageReady) {
      return;
    }
    try {
      await GetStorage().write(
        storageKey,
        _photos.map((photo) => photo.toJson()).toList(),
      );
    } catch (error) {
      AppLogger.error('ProgressPhotoStore._persist', error);
    }
  }
}
