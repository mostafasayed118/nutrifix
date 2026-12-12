import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:nutrifix/core/utils/app_logger.dart';

/// The two device facts the UI adapts to.
///
/// This is a two-method channel rather than a plugin: the app only needs the
/// manufacturer name and the OS app-settings screen.
class DeviceProfile {
  DeviceProfile._();

  static const MethodChannel _channel = MethodChannel(
    'com.nutrifix.app/device',
  );

  /// Brands whose Android builds freeze background apps (Hiber/sceneManager),
  /// which defers scheduled reminders until the app is opened again.
  static const transsionBrands = {'infinix', 'tecno', 'itel'};

  /// Test seam; when set, no platform call is made.
  @visibleForTesting
  static Future<String?> Function()? manufacturerLoader;

  /// Test seam; when set, no platform call is made.
  @visibleForTesting
  static Future<void> Function()? settingsOpener;

  static Future<String?> manufacturer() async {
    final override = manufacturerLoader;
    if (override != null) {
      return override();
    }
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return null;
    }
    try {
      return await _channel.invokeMethod<String>('manufacturer');
    } catch (error) {
      AppLogger.error('DeviceProfile.manufacturer', error);
      return null;
    }
  }

  static bool isTranssion(String? manufacturer) {
    final brand = manufacturer?.toLowerCase();
    return brand != null && transsionBrands.contains(brand);
  }

  static Future<void> openAppSettings() async {
    final override = settingsOpener;
    if (override != null) {
      return override();
    }
    try {
      await _channel.invokeMethod<void>('openAppSettings');
    } catch (error) {
      AppLogger.error('DeviceProfile.openAppSettings', error);
    }
  }
}
