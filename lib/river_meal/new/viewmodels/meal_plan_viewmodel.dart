import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../core/ai/ai_plan_messenger.dart';
import '../../../core/ai/saved_plan_store.dart';
import '../../../core/services/river_ai_service.dart';
import '../../../core/settings/locale_controller.dart';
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

  /// Bumped by [clearAccountState] so a request that started before a logout
  /// cannot write its reply into the next account.
  int _accountEpoch = 0;

  MealPlanViewModel({RiverAiService? aiService})
      : _aiService = aiService ?? RiverAiService();

  /// Reads [writeOverride] per call so the seam set in a test still applies.
  SavedPlanStore get _savedPlans => SavedPlanStore(
        storageKey: MealPlanViewModel.storageKey,
        storage: mealPlanStorage,
        write: writeOverride,
      );

  Future<void> generateMealPlan(Map<String, String> inputs) async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = '';
    mealPlans.value = null;
    final epoch = _accountEpoch;
    try {
      final responseText = await _aiService.generateText(
        buildMealPlanPrompt(inputs, languageCode: _activeLanguageCode()),
      );
      if (epoch != _accountEpoch) {
        return;
      }
      mealPlans.value = MealPlan.fromApiResponse(responseText);
    } catch (e) {
      if (epoch != _accountEpoch) {
        return;
      }
      AppLogger.error('MealPlanViewModel.generateMealPlan', e);
      mealPlans.value = null;
      errorMessage.value = AppStrings.aiMealGenerateFailed;
    } finally {
      if (epoch == _accountEpoch) {
        isLoading.value = false;
      }
    }
  }

  /// Drops the generated plan so a new account never sees the old one.
  void clearAccountState() {
    _accountEpoch++;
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
    final savedPlans = _savedPlans;
    if (savedPlans.contains(
      title: plan.title,
      description: plan.description,
    )) {
      showPlanSavedSnackBar(AppStrings.aiMealSavedSuccess);
      return true;
    }
    try {
      await savedPlans.save(
        title: plan.title,
        description: plan.description,
      );
    } catch (error) {
      AppLogger.error('MealPlanViewModel.saveMealPlan', error);
      showPlanFailureSnackBar(AppStrings.aiSaveFailed);
      return false;
    }
    showPlanSavedSnackBar(AppStrings.aiMealSavedSuccess);
    return true;
  }

  Future<bool> deleteMealPlan(int index) async {
    final savedPlans = _savedPlans;
    // The page passes the index of the plan it shows, and that list skips
    // entries `MealPlan.fromStoredMap` rejects. Deleting that index from the
    // stored list would remove an unreadable row and keep the plan the user
    // tapped, so the visible index is resolved to the stored row by identity.
    final visible = _visiblePlans(savedPlans);
    if (index < 0 || index >= visible.length) {
      return false;
    }
    final target = visible[index];
    final storedIndex = savedPlans.read().indexWhere(
          (entry) =>
              entry['title'] == target.title &&
              entry['description'] == target.description,
        );
    if (storedIndex < 0) {
      return false;
    }
    try {
      await savedPlans.deleteAt(storedIndex);
    } catch (error) {
      AppLogger.error('MealPlanViewModel.deleteMealPlan', error);
      showPlanFailureSnackBar(AppStrings.aiDeleteFailed);
      return false;
    }
    showPlanSavedSnackBar(AppStrings.aiMealDeletedSuccess);
    return true;
  }

  List<MealPlan> getSavedMealPlans() => _visiblePlans(_savedPlans);

  /// The saved plans the page lists, in display order.
  List<MealPlan> _visiblePlans(SavedPlanStore savedPlans) {
    return savedPlans
        .read()
        .map(MealPlan.fromStoredMap)
        .whereType<MealPlan>()
        .toList();
  }
}
