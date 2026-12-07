import 'package:flutter/foundation.dart';

import 'package:nutrifix/view/photo_progress/models/progress_photo.dart';
import 'package:nutrifix/view/photo_progress/progress_photo_repository.dart';

/// Static façade over the single [ProgressPhotoRepository] instance.
///
/// Callers outside the photo progress feature (account-data scopes, tests)
/// keep using these statics unchanged; widgets inside the feature read the
/// same instance through `progressPhotoProvider`.
class ProgressPhotoStore {
  /// The one repository shared by this façade and the provider.
  static final ProgressPhotoRepository instance = ProgressPhotoRepository();

  static const String storageKey = ProgressPhotoRepository.defaultStorageKey;

  /// Test seam for simulating storage write failures.
  @visibleForTesting
  static Future<void> Function(String key, Object value)? get writeOverride =>
      instance.writeOverride;

  @visibleForTesting
  static set writeOverride(
    Future<void> Function(String key, Object value)? override,
  ) =>
      instance.writeOverride = override;

  static List<ProgressPhoto> get photos => instance.photos;

  static int get nextId => instance.nextId;

  static Future<void> load() => instance.load();

  static Future<void> add(ProgressPhoto photo) => instance.add(photo);

  static Future<void> remove(int id) => instance.remove(id);

  static void clear() => instance.clear();

  @visibleForTesting
  static void resetForTest() => instance.resetForTest();
}
