import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/utils/backup_exclusion.dart';
import 'models/progress_photo.dart';
import 'progress_photo_store.dart';

class ProgressPhotoException implements Exception {
  const ProgressPhotoException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ProgressPhotoService {
  ProgressPhotoService({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<ProgressPhoto?> pickAndSave(ImageSource source) async {
    final XFile? picked;
    try {
      picked = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
    } catch (_) {
      throw const ProgressPhotoException(
        'Could not open the camera or gallery. Please try again.',
      );
    }
    if (picked == null) {
      return null;
    }
    try {
      final directory = await getApplicationDocumentsDirectory();
      final progressDirectory = Directory(
        '${directory.path}${Platform.pathSeparator}progress',
      );
      await progressDirectory.create(recursive: true);
      final protected = await BackupExclusion.exclude(progressDirectory.path);
      if (!protected) {
        throw const ProgressPhotoException(
          'Could not protect that photo on this device. Please try again.',
        );
      }
      final path = '${progressDirectory.path}'
          '${Platform.pathSeparator}'
          'photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await picked.saveTo(path);
      await ProgressPhotoStore.load();
      final photo = ProgressPhoto(
        id: ProgressPhotoStore.nextId,
        path: path,
        date: DateTime.now(),
      );
      await ProgressPhotoStore.add(photo);
      return photo;
    } on ProgressPhotoException {
      rethrow;
    } catch (_) {
      throw const ProgressPhotoException(
        'Could not save that photo. Please try again.',
      );
    }
  }
}
