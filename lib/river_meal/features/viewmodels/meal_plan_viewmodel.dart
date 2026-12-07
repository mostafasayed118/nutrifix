import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrifix/core/ai/ai_plan_messenger.dart';
import 'package:nutrifix/core/ai/saved_plan_store.dart';
import 'package:nutrifix/core/services/river_ai_service.dart';
import 'package:nutrifix/core/settings/locale_controller.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/river_meal/features/models/meal_plan_model.dart';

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

class MealPlanState {
  const MealPlanState({
    this.isLoading = false,
    this.plan,
    this.errorMessage = '',
  });

  final bool isLoading;
  final MealPlan? plan;
  final String errorMessage;
}

final NotifierProvider<MealPlanViewModel, MealPlanState> mealPlanProvider =
    NotifierProvider<MealPlanViewModel, MealPlanState>(MealPlanViewModel.new);

// ViewModel to handle the business logic for meal plan generation
class MealPlanViewModel extends Notifier<MealPlanState> {
  static const String storageKey = 'mealPlans';

  /// Test seam for simulating storage write failures.
  @visibleForTesting
  static Future<void> Function(String key, Object value)? writeOverride;

  final mealPlanStorage = AppStorage();

  late RiverAiService _aiService;

  /// Bumped by [clearAccountState] so a request that started before a logout
  /// cannot write its reply into the next account.
  int _accountEpoch = 0;

  @override
  MealPlanState build() {
    _aiService = ref.watch(riverAiServiceProvider);
    _accountEpoch = 0;
    return const MealPlanState();
  }

  /// Reads [writeOverride] per call so the seam set in a test still applies.
  SavedPlanStore get _savedPlans => SavedPlanStore(
        storageKey: MealPlanViewModel.storageKey,
        storage: mealPlanStorage,
        write: writeOverride,
      );

  Future<void> generateMealPlan(Map<String, String> inputs) async {
    if (state.isLoading) return;
    state = const MealPlanState(isLoading: true);
    final epoch = _accountEpoch;
    try {
      final responseText = await _aiService.generateText(
        buildMealPlanPrompt(inputs, languageCode: _activeLanguageCode()),
      );
      if (epoch != _accountEpoch || !ref.mounted) {
        return;
      }
      state = MealPlanState(plan: MealPlan.fromApiResponse(responseText));
    } catch (e) {
      if (epoch != _accountEpoch || !ref.mounted) {
        return;
      }
      AppLogger.error('MealPlanViewModel.generateMealPlan', e);
      state = MealPlanState(
        errorMessage: AppStrings.aiMealGenerateFailed,
      );
    }
  }

  /// Drops the generated plan so a new account never sees the old one.
  void clearAccountState() {
    _accountEpoch++;
    state = const MealPlanState();
  }

  /// Seeds the generated plan; the result page reads it back through the
  /// provider.
  void setMealPlan(MealPlan plan) {
    state = MealPlanState(plan: plan);
  }

  String _activeLanguageCode() => LocaleController.currentLanguageCode;

  Future<bool> saveMealPlan() async {
    final plan = state.plan;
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
    if (index < 0 || index >= savedPlans.read().length) {
      return false;
    }
    try {
      await savedPlans.deleteAt(index);
    } catch (error) {
      AppLogger.error('MealPlanViewModel.deleteMealPlan', error);
      showPlanFailureSnackBar(AppStrings.aiDeleteFailed);
      return false;
    }
    showPlanSavedSnackBar(AppStrings.aiMealDeletedSuccess);
    return true;
  }

  List<MealPlan> getSavedMealPlans() {
    return _savedPlans
        .read()
        .map(MealPlan.fromStoredMap)
        .whereType<MealPlan>()
        .toList();
  }
}
