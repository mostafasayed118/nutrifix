import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Marks user-generated files as excluded from iCloud/iTunes backup on iOS.
///
/// Android already disables app backups in `AndroidManifest.xml`, so this is a
/// no-op there.
class BackupExclusion {
  BackupExclusion._();

  static const MethodChannel _channel = MethodChannel(
    'com.nutrifix.app/backup',
  );

  static Future<void> exclude(String path) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }
    try {
      await _channel.invokeMethod<bool>(
        'excludeFromBackup',
        <String, String>{'path': path},
      );
    } catch (error) {
      debugPrint('BackupExclusion: could not exclude $path: $error');
    }
  }
}
