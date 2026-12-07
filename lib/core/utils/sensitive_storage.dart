import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:nutrifix/core/utils/app_logger.dart';

/// Protects locally stored health data on iOS.
///
/// The native side excludes the app's storage files from iCloud/iTunes backup
/// and applies complete file protection (unreadable while the device is
/// locked). Android already runs with `android:allowBackup="false"` and its
/// own file-based encryption, so this is a no-op there.
class SensitiveStorage {
  SensitiveStorage._();

  static const MethodChannel _channel = MethodChannel(
    'com.nutrifix.app/backup',
  );

  /// Returns `true` only when every existing storage file was protected.
  static Future<bool> harden() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
      return true;
    }
    try {
      final hardened = await _channel.invokeMethod<bool>('hardenStorage');
      if (hardened == true) {
        return true;
      }
      AppLogger.error(
        'SensitiveStorage.harden',
        StateError('The platform did not protect the local storage.'),
      );
      return false;
    } catch (error) {
      AppLogger.error('SensitiveStorage.harden', error);
      return false;
    }
  }
}
