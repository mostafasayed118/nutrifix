import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  static Future<void> clear() async {
    final box = GetStorage();
    for (final key in userKeys) {
      await box.remove(key);
    }
    for (final key in box.getKeys().whereType<String>().toList()) {
      if (key.startsWith('water_')) {
        await box.remove(key);
      }
    }

    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(MedicineController.storageKey);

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

    await _deleteProgressPhotos();
  }

  static Future<void> _deleteProgressPhotos() async {
    try {
      final documents = await getApplicationDocumentsDirectory();
      final directory = Directory(
        '${documents.path}${Platform.pathSeparator}progress',
      );
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    } catch (error) {
      debugPrint('UserDataReset: could not delete progress photos: $error');
    }
  }
}
