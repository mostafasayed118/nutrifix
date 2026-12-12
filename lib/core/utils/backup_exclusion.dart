import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:nutrifix/core/utils/app_logger.dart';

/// Marks user-generated files as excluded from iCloud/iTunes backup on iOS.
///
/// Android already disables app backups in `AndroidManifest.xml`, so this is a
/// no-op there.
class BackupExclusion {
  BackupExclusion._();

  static const MethodChannel _channel = MethodChannel(
    'com.nutrifix.app/backup',
  );

  /// Excludes [path] from backup and applies complete file protection.
  ///
  /// Returns `true` only when the platform confirms it protected the path, so
  /// callers can fail closed instead of silently storing unprotected data.
  static Future<bool> exclude(String path) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
      return true;
    }
    try {
      final protected = await _channel.invokeMethod<bool>(
        'excludeFromBackup',
        <String, String>{'path': path},
      );
      if (protected == true) {
        return true;
      }
      AppLogger.error(
        'BackupExclusion.exclude',
        StateError('The platform did not protect the path.'),
      );
      return false;
    } catch (error) {
      AppLogger.error('BackupExclusion.exclude', error);
      return false;
    }
  }
}
