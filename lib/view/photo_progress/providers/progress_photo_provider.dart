import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nutrifix/view/photo_progress/progress_photo_repository.dart';
import 'package:nutrifix/view/photo_progress/progress_photo_store.dart';

/// The single progress photo repository, shared with the static façade.
///
/// The provider returns [ProgressPhotoStore.instance] instead of building
/// its own repository so feature widgets and façade callers never see
/// divergent state.
final Provider<ProgressPhotoRepository> progressPhotoProvider =
    Provider<ProgressPhotoRepository>(
  (ref) => ProgressPhotoStore.instance,
  name: 'progressPhoto',
);
