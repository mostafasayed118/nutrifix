import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Owns the runtime dark/light choice.
///
/// [AppColor.isDark] is flipped before the reactive flag so any widget that
/// rebuilds during the same frame already reads the new palette.
class ThemeController extends GetxController {
  static const storageKey = 'darkMode';

  static bool _storageReady = false;

  /// In-memory mirror of the persisted flag. It keeps the choice alive when
  /// GetStorage is unavailable (tests, first launch before the container is
  /// ready) and lets a fresh controller read back the last decision.
  static bool _fallbackDark = false;

  final RxBool isDark = false.obs;

  static ThemeController get to => Get.find();

  Future<void> init() async {
    try {
      await GetStorage.init();
      _storageReady = true;
    } catch (error) {
      AppLogger.error('ThemeController.init', error);
    }

    var value = _fallbackDark;
    if (_storageReady) {
      try {
        final stored = GetStorage().read<bool>(storageKey);
        if (stored != null) {
          value = stored;
        }
      } catch (error) {
        AppLogger.error('ThemeController.init', error);
      }
    }
    isDark.value = value;
    AppColor.isDark = value;
  }

  Future<void> setDark(bool value) async {
    AppColor.isDark = value;
    isDark.value = value;
    _fallbackDark = value;
    // MaterialApp re-themes itself, but the routes that never depend on Theme
    // (they read AppColor directly) are not marked dirty. Repaint them on the
    // next frame so the palette applies without a restart; doing it inline
    // breaks the current build phase.
    try {
      if (Get.context != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          try {
            Get.forceAppUpdate();
          } catch (error) {
            AppLogger.error('ThemeController.setDark', error);
          }
        });
      }
    } catch (_) {
      // A unit test has no MaterialApp and no frame scheduler: nothing to repaint.
    }
    if (_storageReady) {
      try {
        await GetStorage().write(storageKey, value);
      } catch (error) {
        AppLogger.error('ThemeController.setDark', error);
      }
    }
  }

  static void resetForTest() {
    _storageReady = false;
    _fallbackDark = false;
  }
}
