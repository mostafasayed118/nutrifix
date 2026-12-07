import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/core/utils/ui_reassemble.dart';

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
/// [AppColor.isDark] is flipped before [state] so any widget that rebuilds in
/// the same frame already reads the new palette.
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
    // MaterialApp re-themes itself, but the routes that never depend on Theme
    // (they read AppColor directly) are not marked dirty. Repaint them after
    // the frame so the palette applies without a restart.
    try {
      final WidgetsBinding binding = WidgetsBinding.instance;
      if (binding.rootElement != null) {
        binding.addPostFrameCallback((_) => reassembleUi());
      }
    } catch (_) {
      // A unit test has no MaterialApp and no frame scheduler: nothing to
      // repaint.
    }
    if (_storageReady) {
      try {
        await ref.read(storageProvider).write(storageKey, value);
      } catch (error) {
        AppLogger.error('ThemeController.setDark', error);
      }
    }
  }

  void _apply(bool value) {
    AppColor.isDark = value;
    _fallbackDark = value;
    state = ThemeState(isDark: value);
  }

  static void resetForTest() {
    _storageReady = false;
    _fallbackDark = false;
  }
}
