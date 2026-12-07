import 'package:nutrifix/view/photo_progress/progress_photo_repository.dart';

/// Singleton holder for the one [ProgressPhotoRepository] instance.
///
/// The provider and every caller share [instance]; the class exposes no
/// behaviour of its own.
class ProgressPhotoStore {
  const ProgressPhotoStore._();

  /// The one repository shared by the provider and all callers.
  static final ProgressPhotoRepository instance = ProgressPhotoRepository();
}
