import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/core/utils/backup_exclusion.dart';
import 'package:nutrifix/view/photo_progress/models/progress_photo.dart';
import 'package:nutrifix/view/photo_progress/progress_photo_repository.dart';
import 'package:nutrifix/view/photo_progress/progress_photo_store.dart';
import 'package:path_provider/path_provider.dart';

/// Why adding a photo failed, so the UI can show a localized message
/// instead of raw exception text.
enum ProgressPhotoFailure { pickerUnavailable, protectionFailed, saveFailed }

class ProgressPhotoException implements Exception {
  const ProgressPhotoException(this.failure);

  final ProgressPhotoFailure failure;

  @override
  String toString() => 'ProgressPhotoException(${failure.name})';
}

class ProgressPhotoService {
  ProgressPhotoService(
      {ImagePicker? picker, ProgressPhotoRepository? repository})
      : _picker = picker ?? ImagePicker(),
        _repository = repository ?? ProgressPhotoStore.instance;

  final ImagePicker _picker;

  /// The store shared with the widget that created this service.
  final ProgressPhotoRepository _repository;

  /// Test seam for the store write, so a failing persist can be simulated
  /// without a real storage failure.
  @visibleForTesting
  static Future<void> Function(ProgressPhoto photo) persistPhoto =
      ProgressPhotoStore.instance.add;

  Future<ProgressPhoto?> pickAndSave(ImageSource source) async {
    final XFile? picked;
    try {
      picked = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
    } catch (error) {
      AppLogger.error('ProgressPhotoService.pickImage', error);
      throw const ProgressPhotoException(
        ProgressPhotoFailure.pickerUnavailable,
      );
    }
    if (picked == null) {
      return null;
    }
    String? savedPath;
    try {
      final directory = await getApplicationDocumentsDirectory();
      final progressDirectory = Directory(
        '${directory.path}${Platform.pathSeparator}progress',
      );
      await progressDirectory.create(recursive: true);
      final protected = await BackupExclusion.exclude(progressDirectory.path);
      if (!protected) {
        throw const ProgressPhotoException(
          ProgressPhotoFailure.protectionFailed,
        );
      }
      final path = '${progressDirectory.path}'
          '${Platform.pathSeparator}'
          'photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
      savedPath = path;
      await picked.saveTo(path);
      await _repository.load();
      final photo = ProgressPhoto(
        id: _repository.nextId,
        path: path,
        date: DateTime.now(),
      );
      await persistPhoto(photo);
      return photo;
    } on ProgressPhotoException {
      rethrow;
    } catch (error) {
      // The file may already be on disk while the store write failed; the
      // gallery only reads the store, so leaving it behind would leak
      // invisible files. Remove it before reporting the failure.
      AppLogger.error('ProgressPhotoService.pickAndSave', error);
      final orphan = savedPath;
      if (orphan != null) {
        try {
          await File(orphan).delete();
        } catch (_) {
          // Best effort: the account wipe deletes the whole directory.
        }
      }
      throw const ProgressPhotoException(ProgressPhotoFailure.saveFailed);
    }
  }
}
