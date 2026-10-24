import 'dart:async';

import 'package:fitness_workout_app_1/core/utils/app_logger.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class LocaleController extends GetxController {
  static const storageKey = 'appLocale';
  static bool _storageReady = false;

  final Rx<Locale> locale = const Locale('en').obs;

  static LocaleController get to => Get.find();

  Future<void> init() async {
    try {
      await GetStorage.init();
      final stored = GetStorage().read<String>(storageKey);
      if (stored == 'en' || stored == 'ar') {
        locale.value = Locale(stored!);
      }
      _storageReady = true;
    } catch (error) {
      AppLogger.error('LocaleController.init', error);
    }
  }

  Future<void> setLocale(Locale value) async {
    locale.value = value;
    if (_storageReady) {
      try {
        GetStorage().write(storageKey, value.languageCode);
      } catch (error) {
        AppLogger.error('LocaleController.setLocale', error);
      }
    }
    AppStrings.attach(await AppLocalizations.delegate.load(value));
    // Not awaited: Get.updateLocale forces a full reassemble and waits for the
    // next frame, which never arrives inside a widget test.
    unawaited(Get.updateLocale(value));
  }

  Future<void> toggle() async {
    await setLocale(Locale(locale.value.languageCode == 'en' ? 'ar' : 'en'));
  }
}
