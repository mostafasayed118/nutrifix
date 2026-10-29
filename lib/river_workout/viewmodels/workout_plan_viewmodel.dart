import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../core/services/river_ai_service.dart';
import '../../core/settings/locale_controller.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_logger.dart';
import '../../core/utils/app_strings.dart';
import '../models/workout_plan_model.dart';

String _languageName(String code) => code == 'ar' ? 'Arabic' : 'English';

String buildWorkoutPlanPrompt(
  Map<String, String> inputs, {
  required String languageCode,
}) {
  final language = _languageName(languageCode);
  final buffer = StringBuffer()
    ..writeln(
      'Create a personalized workout plan from the user details below.',
    )
    ..writeln('Use sets, reps and metric units (kg, cm, minutes).')
    ..writeln()
    ..writeln('User details:');
  inputs.forEach((key, value) {
    buffer.writeln('- $key: $value');
  });
  buffer
    ..writeln()
    ..writeln('Respond in $language (language code: $languageCode).')
    ..writeln('Use exactly this format:')
    ..writeln('Title: <short plan title>')
    ..writeln('Description: <day-by-day exercises>')
    ..writeln(
      'Keep it general fitness guidance only; do not give medical advice.',
    );
  return buffer.toString().trim();
}

class WorkoutPlanViewModel extends GetxController {
  static const String storageKey = 'workoutPlans';

  /// Test seam for simulating storage write failures.
  @visibleForTesting
  static Future<void> Function(String key, Object value)? writeOverride;

  var isLoading = false.obs;
  var workoutPlan = Rxn<WorkoutPlan>();
  var errorMessage = ''.obs;

  final RiverAiService _aiService;

  final workoutPlanStorage = GetStorage();

  WorkoutPlanViewModel({RiverAiService? aiService})
      : _aiService = aiService ?? RiverAiService();

  Future<void> generateWorkoutPlan(Map<String, String> inputs) async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = '';
    workoutPlan.value = null;
    try {
      final responseText = await _aiService.generateText(
        buildWorkoutPlanPrompt(inputs, languageCode: _activeLanguageCode()),
      );
      workoutPlan.value = WorkoutPlan.fromApiResponse(responseText);
    } catch (e) {
      AppLogger.error('WorkoutPlanViewModel.generateWorkoutPlan', e);
      workoutPlan.value = null;
      errorMessage.value = AppStrings.aiWorkoutGenerateFailed;
    } finally {
      isLoading.value = false;
    }
  }

  /// Drops the generated plan so a new account never sees the old one.
  void clearAccountState() {
    workoutPlan.value = null;
    errorMessage.value = '';
    isLoading.value = false;
  }

  String _activeLanguageCode() {
    if (Get.isRegistered<LocaleController>()) {
      return LocaleController.to.locale.value.languageCode;
    }
    return 'en';
  }

  Future<bool> saveWorkoutPlan() async {
    final plan = workoutPlan.value;
    if (plan == null) {
      return false;
    }
    final plans = _storedPlans();
    final alreadySaved = plans.any(
      (item) =>
          item is Map &&
          item['title'] == plan.title &&
          item['description'] == plan.description,
    );
    if (alreadySaved) {
      _showSuccess(AppStrings.aiWorkoutSavedSuccess);
      return true;
    }
    final original = List<dynamic>.of(plans);
    plans.add({
      'title': plan.title,
      'subtitle': plan.subtitle,
      'description': plan.description,
    });
    try {
      await _writePlans(plans);
    } catch (error) {
      AppLogger.error('WorkoutPlanViewModel.saveWorkoutPlan', error);
      workoutPlanStorage.writeInMemory(storageKey, original);
      _showFailure(AppStrings.aiSaveFailed);
      return false;
    }
    _showSuccess(AppStrings.aiWorkoutSavedSuccess);
    return true;
  }

  Future<bool> deleteWorkoutPlan(int index) async {
    final plans = _storedPlans();
    if (index < 0 || index >= plans.length) {
      return false;
    }
    final original = List<dynamic>.of(plans);
    plans.removeAt(index);
    try {
      await _writePlans(plans);
    } catch (error) {
      AppLogger.error('WorkoutPlanViewModel.deleteWorkoutPlan', error);
      workoutPlanStorage.writeInMemory(storageKey, original);
      _showFailure(AppStrings.aiDeleteFailed);
      return false;
    }
    _showSuccess(AppStrings.aiWorkoutDeletedSuccess);
    return true;
  }

  void _showSuccess(String message) {
    Get.snackbar(
      AppStrings.commonSuccess,
      message,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      backgroundColor: AppColor.primarySurface,
      colorText: AppColor.onPrimary,
      borderRadius: 10,
      margin: const EdgeInsets.all(10),
      isDismissible: true,
      shouldIconPulse: true,
      dismissDirection: DismissDirection.horizontal,
      icon: Icon(Icons.check, color: AppColor.onPrimary),
    );
  }

  void _showFailure(String message) {
    Get.snackbar(
      AppStrings.commonError,
      message,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
      backgroundColor: AppColor.red,
      colorText: AppColor.onPrimary,
      borderRadius: 10,
      margin: const EdgeInsets.all(10),
      isDismissible: true,
      shouldIconPulse: true,
      dismissDirection: DismissDirection.horizontal,
      icon: Icon(Icons.error, color: AppColor.onPrimary),
    );
  }

  List<WorkoutPlan> getSavedWorkoutPlans() {
    return _storedPlans()
        .map(WorkoutPlan.fromStoredMap)
        .whereType<WorkoutPlan>()
        .toList();
  }

  Future<void> _writePlans(List<dynamic> plans) {
    final override = writeOverride;
    if (override != null) {
      return override(storageKey, plans);
    }
    return workoutPlanStorage.write(storageKey, plans);
  }

  List<dynamic> _storedPlans() {
    try {
      return List<dynamic>.of(
        workoutPlanStorage.read<List>(storageKey) ?? const [],
      );
    } catch (error) {
      AppLogger.error('WorkoutPlanViewModel.storage', error);
      return <dynamic>[];
    }
  }
}
