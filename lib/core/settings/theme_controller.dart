import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/utils/app_logger.dart';

/// The runtime dark/light choice.
class ThemeState {
  const ThemeState({required this.isDark});

  final bool isDark;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is ThemeState && other.isDark == isDark;

  @override
  int get hashCode => isDark.hashCode;
}

final NotifierProvider<ThemeController, ThemeState> themeProvider =
    NotifierProvider<ThemeController, ThemeState>(ThemeController.new);

/// Owns the runtime dark/light choice.
///
/// MaterialApp watches [state] and rebuilds with the matching ThemeData, so
/// widgets that read the theme through their BuildContext update in the same
/// frame without any global palette flag.
class ThemeController extends Notifier<ThemeState> {
  static const storageKey = 'darkMode';

  static bool _storageReady = false;

  /// In-memory mirror of the persisted flag. It keeps the choice alive when
  /// AppStorage is unavailable (tests, first launch before the container is
  /// ready) and lets a fresh controller read back the last decision.
  static bool _fallbackDark = false;

  @override
  ThemeState build() => const ThemeState(isDark: false);

  Future<void> init() async {
    try {
      await ref.read(storageProvider).ensureReady();
      _storageReady = true;
    } catch (error) {
      AppLogger.error('ThemeController.init', error);
    }

    var value = _fallbackDark;
    if (_storageReady) {
      try {
        final stored = ref.read(storageProvider).read<bool>(storageKey);
        if (stored != null) {
          value = stored;
        }
      } catch (error) {
        AppLogger.error('ThemeController.init', error);
      }
    }
    _apply(value);
  }

  Future<void> setDark(bool value) async {
    _apply(value);
    if (_storageReady) {
      try {
        await ref.read(storageProvider).write(storageKey, value);
      } catch (error) {
        AppLogger.error('ThemeController.setDark', error);
      }
    }
  }

  void _apply(bool value) {
    _fallbackDark = value;
    state = ThemeState(isDark: value);
  }

  static void resetForTest() {
    _storageReady = false;
    _fallbackDark = false;
  }
}
