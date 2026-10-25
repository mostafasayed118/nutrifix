import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:fitness_workout_app_1/core/utils/app_logger.dart';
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
