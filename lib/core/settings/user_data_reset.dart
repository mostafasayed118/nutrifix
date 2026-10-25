import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/app_logger.dart';

import '../../notification/local_notification_service.dart';
import '../../view/home/daily_target_store.dart';
import '../../view/meal_planner/meal_schedule_store.dart';
import '../../view/photo_progress/progress_photo_store.dart';
import '../../view/sleep_tracker/sleep_alarm_store.dart';
import '../../view/workout_tracker/workout_schedule_store.dart';
import '../controller/medicine_controller.dart';
import '../controller/water_controller.dart';
import 'ai_consent.dart';
import 'local_profile.dart';

/// Removes the signed-in user's health data from the device.
///
/// Theme, locale and onboarding preferences are intentionally kept: they are
/// device preferences, not account data.
class UserDataReset {
  UserDataReset._();

  static const List<String> userKeys = <String>[
    LocalProfile.storageKey,
    MedicineController.storageKey,
    ProgressPhotoStore.storageKey,
    WorkoutScheduleStore.storageKey,
    MealScheduleStore.storageKey,
    SleepAlarmStore.storageKey,
    DailyTargetStore.storageKey,
    AiConsent.storageKey,
  ];

  /// Test seam: cancels every notification the previous user scheduled.
  @visibleForTesting
  static Future<void> Function() cancelNotifications =
      LocalNotificationService.cancelAll;

  /// Test seam: the process-wide consent flag is not observable from storage.
  @visibleForTesting
  static void Function() resetConsentCache = AiConsent.resetCache;

  static Future<void> clear() async {
    final failures = <String>[];

    try {
      await cancelNotifications();
    } catch (error) {
      AppLogger.error('UserDataReset.cancelNotifications', error);
      failures.add('notifications');
    }

    try {
      resetConsentCache();
    } catch (error) {
      AppLogger.error('UserDataReset.resetConsentCache', error);
      failures.add('ai consent');
    }

    final box = GetStorage();
    for (final key in userKeys) {
      try {
        await box.remove(key);
      } catch (error) {
        AppLogger.error('UserDataReset.remove $key', error);
        failures.add(key);
      }
    }
    for (final key in box.getKeys().whereType<String>().toList()) {
      if (key.startsWith('water_')) {
        try {
          await box.remove(key);
        } catch (error) {
          AppLogger.error('UserDataReset.remove $key', error);
          failures.add(key);
        }
      }
    }

    try {
      final preferences = await SharedPreferences.getInstance();
      if (!await preferences.remove(MedicineController.storageKey)) {
        failures.add(MedicineController.storageKey);
      }
    } catch (error) {
      AppLogger.error('UserDataReset.remove medicines', error);
      failures.add(MedicineController.storageKey);
    }

    if (Get.isRegistered<MedicineController>()) {
      Get.find<MedicineController>().medicines.clear();
    }
    if (Get.isRegistered<WaterController>()) {
      Get.find<WaterController>().waterIntake.value = 0;
    }

    ProgressPhotoStore.clear();
    WorkoutScheduleStore.clear();
    MealScheduleStore.clear();
    SleepAlarmStore.clear();
    DailyTargetStore.clear();

    if (!await _deleteProgressPhotos()) {
      failures.add('progress photos');
    }

    if (failures.isNotEmpty) {
      throw UserDataResetException(failures);
    }
  }

  static Future<bool> _deleteProgressPhotos() async {
    try {
      final documents = await getApplicationDocumentsDirectory();
      final directory = Directory(
        '${documents.path}${Platform.pathSeparator}progress',
      );
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
      return true;
    } catch (error) {
      AppLogger.error('UserDataReset.deleteProgressPhotos', error);
      return false;
    }
  }
}

class UserDataResetException implements Exception {
  UserDataResetException(this.failures);

  final List<String> failures;

  @override
  String toString() => 'Could not clear user data: ${failures.join(', ')}';
}
