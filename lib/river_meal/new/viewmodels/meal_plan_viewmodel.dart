import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../core/services/river_ai_service.dart';
import '../../../core/settings/locale_controller.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_logger.dart';
import '../../../core/utils/app_strings.dart';
import '../models/meal_plan_model.dart';

String _languageName(String code) => code == 'ar' ? 'Arabic' : 'English';

String buildMealPlanPrompt(
  Map<String, String> inputs, {
  required String languageCode,
}) {
  final language = _languageName(languageCode);
  final buffer = StringBuffer()
    ..writeln('Create a personalized meal plan from the user details below.')
    ..writeln('Use realistic portions and metric units (g, ml, kcal).')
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
    ..writeln('Description: <day-by-day meals>')
    ..writeln(
      'Keep it general wellness guidance only; do not give medical advice.',
    );
  return buffer.toString().trim();
}

// ViewModel to handle the business logic for meal plan generation
class MealPlanViewModel extends GetxController {
  static const String storageKey = 'mealPlans';

  /// Test seam for simulating storage write failures.
  @visibleForTesting
  static Future<void> Function(String key, Object value)? writeOverride;

  var isLoading = false.obs;
  var mealPlans = Rxn<MealPlan>();
  var errorMessage = ''.obs;

  final mealPlanStorage = GetStorage();

  final RiverAiService _aiService;

  MealPlanViewModel({RiverAiService? aiService})
      : _aiService = aiService ?? RiverAiService();

  Future<void> generateMealPlan(Map<String, String> inputs) async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = '';
    mealPlans.value = null;
    try {
      final responseText = await _aiService.generateText(
        buildMealPlanPrompt(inputs, languageCode: _activeLanguageCode()),
      );
      mealPlans.value = MealPlan.fromApiResponse(responseText);
    } catch (e) {
      AppLogger.error('MealPlanViewModel.generateMealPlan', e);
      mealPlans.value = null;
      errorMessage.value = AppStrings.aiMealGenerateFailed;
    } finally {
      isLoading.value = false;
    }
  }

  /// Drops the generated plan so a new account never sees the old one.
  void clearAccountState() {
    mealPlans.value = null;
    errorMessage.value = '';
    isLoading.value = false;
  }

  String _activeLanguageCode() {
    if (Get.isRegistered<LocaleController>()) {
      return LocaleController.to.locale.value.languageCode;
    }
    return 'en';
  }

  Future<bool> saveMealPlan() async {
    final plan = mealPlans.value;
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
      _showSuccess(AppStrings.aiMealSavedSuccess);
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
      AppLogger.error('MealPlanViewModel.saveMealPlan', error);
      mealPlanStorage.writeInMemory(storageKey, original);
      _showFailure(AppStrings.aiSaveFailed);
      return false;
    }
    _showSuccess(AppStrings.aiMealSavedSuccess);
    return true;
  }

  Future<bool> deleteMealPlan(int index) async {
    final plans = _storedPlans();
    if (index < 0 || index >= plans.length) {
      return false;
    }
    final original = List<dynamic>.of(plans);
    plans.removeAt(index);
    try {
      await _writePlans(plans);
    } catch (error) {
      AppLogger.error('MealPlanViewModel.deleteMealPlan', error);
      mealPlanStorage.writeInMemory(storageKey, original);
      _showFailure(AppStrings.aiDeleteFailed);
      return false;
    }
    _showSuccess(AppStrings.aiMealDeletedSuccess);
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

  List<MealPlan> getSavedMealPlans() {
    return _storedPlans()
        .map(MealPlan.fromStoredMap)
        .whereType<MealPlan>()
        .toList();
  }

  Future<void> _writePlans(List<dynamic> plans) {
    final override = writeOverride;
    if (override != null) {
      return override(storageKey, plans);
    }
    return mealPlanStorage.write(storageKey, plans);
  }

  List<dynamic> _storedPlans() {
    try {
      return List<dynamic>.of(
        mealPlanStorage.read<List>(storageKey) ?? const [],
      );
    } catch (error) {
      AppLogger.error('MealPlanViewModel.storage', error);
      return <dynamic>[];
    }
  }
}
