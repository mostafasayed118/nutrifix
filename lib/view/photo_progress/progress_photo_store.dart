import 'package:flutter/foundation.dart';
import 'package:nutrifix/core/storage/snapshot_entry_store.dart';

import 'package:nutrifix/view/photo_progress/models/progress_photo.dart';

/// Progress photos persisted under one storage key.
///
/// All load/mutation/rollback machinery lives in [SnapshotEntryStore];
/// this class only supplies the entry conversions.
class ProgressPhotoStore {
  static const String storageKey = 'progressPhotos';

  /// Deliberately uncapped: entries are file-backed user artifacts, so
  /// pruning here would orphan the image files on disk.
  static final SnapshotEntryStore<ProgressPhoto> _store =
      SnapshotEntryStore<ProgressPhoto>(
    storageKey: storageKey,
    storeName: 'ProgressPhotoStore',
    idOf: (photo) => photo.id,
    fromJson: ProgressPhoto.fromJson,
    toJson: (photo) => photo.toJson(),
  );

  /// Test seam for simulating storage write failures.
  @visibleForTesting
  static Future<void> Function(String key, Object value)? get writeOverride =>
      _store.writeOverride;

  @visibleForTesting
  static set writeOverride(
    Future<void> Function(String key, Object value)? override,
  ) =>
      _store.writeOverride = override;

  static List<ProgressPhoto> get photos => _store.entries;

  static int get nextId => _store.nextId;

  static Future<void> load() => _store.load();

  static Future<void> add(ProgressPhoto photo) => _store.add(photo);

  static Future<void> remove(int id) => _store.remove(id);

  static void clear() => _store.clear();

  @visibleForTesting
  static void resetForTest() => _store.resetForTest();
}
