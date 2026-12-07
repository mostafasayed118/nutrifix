import 'package:nutrifix/core/storage/snapshot_entry_store.dart';

import 'package:nutrifix/view/photo_progress/models/progress_photo.dart';

/// Progress photos persisted under one storage key.
///
/// All load/mutation/rollback machinery lives in [SnapshotEntryStore];
/// this class only supplies the entry conversions.
///
/// One instance exists in the app: [ProgressPhotoStore.instance], which the
/// static façade and `progressPhotoProvider` both expose.
class ProgressPhotoRepository {
  /// The `AppStorage` key the photos persist under.
  ///
  /// Const so callers that need it in const contexts (account-data scopes)
  /// keep working; the instance exposes it as [storageKey].
  static const String defaultStorageKey = 'progressPhotos';

  /// Deliberately uncapped: entries are file-backed user artifacts, so
  /// pruning here would orphan the image files on disk.
  final SnapshotEntryStore<ProgressPhoto> _store =
      SnapshotEntryStore<ProgressPhoto>(
    storageKey: defaultStorageKey,
    storeName: 'ProgressPhotoStore',
    idOf: (photo) => photo.id,
    fromJson: ProgressPhoto.fromJson,
    toJson: (photo) => photo.toJson(),
  );

  /// The `AppStorage` key the photos persist under.
  String get storageKey => defaultStorageKey;

  /// Test seam for simulating storage write failures. Unannotated here
  /// because the static façade is the public surface and carries the
  /// `@visibleForTesting` restriction on its forwarding accessor.
  Future<void> Function(String key, Object value)? get writeOverride =>
      _store.writeOverride;

  set writeOverride(
    Future<void> Function(String key, Object value)? override,
  ) =>
      _store.writeOverride = override;

  List<ProgressPhoto> get photos => _store.entries;

  int get nextId => _store.nextId;

  Future<void> load() => _store.load();

  Future<void> add(ProgressPhoto photo) => _store.add(photo);

  Future<void> remove(int id) => _store.remove(id);

  void clear() => _store.clear();

  void resetForTest() => _store.resetForTest();
}
