import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/core/utils/ui_reassemble.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

final NotifierProvider<LocaleController, Locale> localeProvider =
    NotifierProvider<LocaleController, Locale>(LocaleController.new);

/// The runtime language choice.
class LocaleController extends Notifier<Locale> {
  static const storageKey = 'appLocale';

  static bool _storageReady = false;

  /// In-memory mirror of the persisted value. It keeps the last decision alive
  /// when AppStorage is unavailable (tests, first launch) and backs the small
  /// legacy readers that have no provider access yet.
  static Locale _fallback = const Locale('en');

  /// Language code of the last applied locale.
  ///
  /// Temporary seam for the plan view models, which are not providers yet.
  /// They move to the provider in the plan wave and this getter disappears.
  static String get currentLanguageCode => _fallback.languageCode;

  @override
  Locale build() => _fallback;

  Future<void> init() async {
    try {
      await ref.read(storageProvider).ensureReady();
      _storageReady = true;
    } catch (error) {
      AppLogger.error('LocaleController.init', error);
    }

    var value = _fallback;
    if (_storageReady) {
      try {
        final stored = ref.read(storageProvider).read<String>(storageKey);
        if (stored == 'en' || stored == 'ar') {
          value = Locale(stored!);
        }
      } catch (error) {
        AppLogger.error('LocaleController.init', error);
      }
    }
    await _apply(value);
  }

  Future<void> setLocale(Locale value) async {
    if (_storageReady) {
      try {
        await ref.read(storageProvider).write(storageKey, value.languageCode);
      } catch (error) {
        AppLogger.error('LocaleController.setLocale', error);
      }
    }
    await _apply(value);
  }

  /// Loads the strings before the locale reaches the tree, so no frame renders
  /// the new language with the old [AppStrings] facade.
  Future<void> _apply(Locale value) async {
    _fallback = value;
    try {
      AppStrings.attach(await AppLocalizations.delegate.load(value));
    } catch (error) {
      AppLogger.error('LocaleController.load', error);
    }
    state = value;
    // Widgets that read AppStrings statically (not through Theme/Localizations)
    // are not dirtied by the locale change; repaint them from the root.
    reassembleUi();
  }

  static void resetForTest() {
    _storageReady = false;
    _fallback = const Locale('en');
  }
}
