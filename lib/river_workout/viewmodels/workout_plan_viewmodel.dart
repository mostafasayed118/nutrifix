import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../core/ai/ai_plan_messenger.dart';
import '../../core/ai/saved_plan_store.dart';
import '../../core/services/river_ai_service.dart';
import '../../core/settings/locale_controller.dart';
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

  /// Bumped by [clearAccountState] so a request that started before a logout
  /// cannot write its reply into the next account.
  int _accountEpoch = 0;

  WorkoutPlanViewModel({RiverAiService? aiService})
      : _aiService = aiService ?? RiverAiService();

  /// Reads [writeOverride] per call so the seam set in a test still applies.
  SavedPlanStore get _savedPlans => SavedPlanStore(
        storageKey: WorkoutPlanViewModel.storageKey,
        storage: workoutPlanStorage,
        write: writeOverride,
      );

  Future<void> generateWorkoutPlan(Map<String, String> inputs) async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = '';
    workoutPlan.value = null;
    final epoch = _accountEpoch;
    try {
      final responseText = await _aiService.generateText(
        buildWorkoutPlanPrompt(inputs, languageCode: _activeLanguageCode()),
      );
      if (epoch != _accountEpoch) {
        return;
      }
      workoutPlan.value = WorkoutPlan.fromApiResponse(responseText);
    } catch (e) {
      if (epoch != _accountEpoch) {
        return;
      }
      AppLogger.error('WorkoutPlanViewModel.generateWorkoutPlan', e);
      workoutPlan.value = null;
      errorMessage.value = AppStrings.aiWorkoutGenerateFailed;
    } finally {
      if (epoch == _accountEpoch) {
        isLoading.value = false;
      }
    }
  }

  /// Drops the generated plan so a new account never sees the old one.
  void clearAccountState() {
    _accountEpoch++;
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
    final savedPlans = _savedPlans;
    if (savedPlans.contains(
      title: plan.title,
      description: plan.description,
    )) {
      showPlanSavedSnackBar(AppStrings.aiWorkoutSavedSuccess);
      return true;
    }
    try {
      await savedPlans.save(
        title: plan.title,
        description: plan.description,
      );
    } catch (error) {
      AppLogger.error('WorkoutPlanViewModel.saveWorkoutPlan', error);
      showPlanFailureSnackBar(AppStrings.aiSaveFailed);
      return false;
    }
    showPlanSavedSnackBar(AppStrings.aiWorkoutSavedSuccess);
    return true;
  }

  Future<bool> deleteWorkoutPlan(int index) async {
    final savedPlans = _savedPlans;
    // The page passes the index of the plan it shows, and that list skips
    // entries `WorkoutPlan.fromStoredMap` rejects. Deleting that index from
    // the stored list would remove an unreadable row and keep the plan the
    // user tapped, so the visible index is resolved to the stored row by
    // identity.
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
      AppLogger.error('WorkoutPlanViewModel.deleteWorkoutPlan', error);
      showPlanFailureSnackBar(AppStrings.aiDeleteFailed);
      return false;
    }
    showPlanSavedSnackBar(AppStrings.aiWorkoutDeletedSuccess);
    return true;
  }

  List<WorkoutPlan> getSavedWorkoutPlans() => _visiblePlans(_savedPlans);

  /// The saved plans the page lists, in display order.
  List<WorkoutPlan> _visiblePlans(SavedPlanStore savedPlans) {
    return savedPlans
        .read()
        .map(WorkoutPlan.fromStoredMap)
        .whereType<WorkoutPlan>()
        .toList();
  }
}
