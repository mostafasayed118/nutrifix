import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_ar.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';

final NotifierProvider<LocaleController, Locale> localeProvider =
    NotifierProvider<LocaleController, Locale>(LocaleController.new);

/// The generated localizations for the current locale.
///
/// Non-widget code (controllers, services, validators) reads strings through
/// this provider instead of a mutable static facade. Widgets should prefer
/// `AppLocalizations.of(context)`.
final Provider<AppLocalizations> appLocalizationsProvider =
    Provider<AppLocalizations>((ref) {
  final locale = ref.watch(localeProvider);
  return locale.languageCode == 'ar'
      ? AppLocalizationsAr()
      : AppLocalizationsEn();
});

/// The runtime language choice.
class LocaleController extends Notifier<Locale> {
  static const storageKey = 'appLocale';

  static bool _storageReady = false;

  /// In-memory mirror of the persisted value. It keeps the last decision alive
  /// when AppStorage is unavailable (tests, first launch).
  static Locale _fallback = const Locale('en');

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

  Future<void> _apply(Locale value) async {
    _fallback = value;
    state = value;
  }

  static void resetForTest() {
    _storageReady = false;
    _fallback = const Locale('en');
  }
}
