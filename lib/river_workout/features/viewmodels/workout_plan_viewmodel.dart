import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrifix/core/ai/ai_plan_messenger.dart';
import 'package:nutrifix/core/ai/saved_plan_store.dart';
import 'package:nutrifix/core/services/river_ai_service.dart';
import 'package:nutrifix/core/settings/locale_controller.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/river_workout/features/models/workout_plan_model.dart';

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

class WorkoutPlanState {
  const WorkoutPlanState({
    this.isLoading = false,
    this.plan,
    this.errorMessage = '',
  });

  final bool isLoading;
  final WorkoutPlan? plan;
  final String errorMessage;
}

final NotifierProvider<WorkoutPlanViewModel, WorkoutPlanState>
    workoutPlanProvider =
    NotifierProvider<WorkoutPlanViewModel, WorkoutPlanState>(
  WorkoutPlanViewModel.new,
);

class WorkoutPlanViewModel extends Notifier<WorkoutPlanState> {
  static const String storageKey = 'workoutPlans';

  /// Test seam for simulating storage write failures.
  @visibleForTesting
  static Future<void> Function(String key, Object value)? writeOverride;

  final workoutPlanStorage = AppStorage();

  late RiverAiService _aiService;

  /// Bumped by [clearAccountState] so a request that started before a logout
  /// cannot write its reply into the next account.
  int _accountEpoch = 0;

  @override
  WorkoutPlanState build() {
    _aiService = ref.watch(riverAiServiceProvider);
    _accountEpoch = 0;
    return const WorkoutPlanState();
  }

  /// Reads [writeOverride] per call so the seam set in a test still applies.
  SavedPlanStore get _savedPlans => SavedPlanStore(
        storageKey: WorkoutPlanViewModel.storageKey,
        storage: workoutPlanStorage,
        write: writeOverride,
      );

  Future<void> generateWorkoutPlan(Map<String, String> inputs) async {
    if (state.isLoading) return;
    state = const WorkoutPlanState(isLoading: true);
    final epoch = _accountEpoch;
    try {
      final responseText = await _aiService.generateText(
        buildWorkoutPlanPrompt(inputs, languageCode: _activeLanguageCode()),
      );
      if (epoch != _accountEpoch || !ref.mounted) {
        return;
      }
      state = WorkoutPlanState(
        plan: WorkoutPlan.fromApiResponse(responseText),
      );
    } catch (e) {
      if (epoch != _accountEpoch || !ref.mounted) {
        return;
      }
      AppLogger.error('WorkoutPlanViewModel.generateWorkoutPlan', e);
      state = WorkoutPlanState(
        errorMessage: AppStrings.aiWorkoutGenerateFailed,
      );
    }
  }

  /// Drops the generated plan so a new account never sees the old one.
  void clearAccountState() {
    _accountEpoch++;
    state = const WorkoutPlanState();
  }

  /// Seeds the generated plan; the result page reads it back through the
  /// provider.
  void setWorkoutPlan(WorkoutPlan plan) {
    state = WorkoutPlanState(plan: plan);
  }

  String _activeLanguageCode() => LocaleController.currentLanguageCode;

  Future<bool> saveWorkoutPlan() async {
    final plan = state.plan;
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
    if (index < 0 || index >= savedPlans.read().length) {
      return false;
    }
    try {
      await savedPlans.deleteAt(index);
    } catch (error) {
      AppLogger.error('WorkoutPlanViewModel.deleteWorkoutPlan', error);
      showPlanFailureSnackBar(AppStrings.aiDeleteFailed);
      return false;
    }
    showPlanSavedSnackBar(AppStrings.aiWorkoutDeletedSuccess);
    return true;
  }

  List<WorkoutPlan> getSavedWorkoutPlans() {
    return _savedPlans
        .read()
        .map(WorkoutPlan.fromStoredMap)
        .whereType<WorkoutPlan>()
        .toList();
  }
}
