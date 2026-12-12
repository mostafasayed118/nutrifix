import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/ai/saved_plan_actions.dart';
import 'package:nutrifix/core/ai/saved_plan_store.dart';
import 'package:nutrifix/core/services/river_ai_service.dart';
import 'package:nutrifix/core/settings/locale_controller.dart';
import 'package:nutrifix/core/storage/storage.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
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

/// The one meal-plan store per container (P31): a single instance so its
/// generation guard is shared by every operation, instead of a fresh
/// store per getter.
final Provider<SavedPlanStore> mealSavedPlanStoreProvider =
    Provider<SavedPlanStore>(
  (ref) => SavedPlanStore(
    storageKey: MealPlanViewModel.storageKey,
    storage: ref.watch(storageProvider),
  ),
  name: 'mealSavedPlanStore',
);

// ViewModel to handle the business logic for meal plan generation
class MealPlanViewModel extends Notifier<MealPlanState>
    with SavedPlanActions<MealPlan> {
  static const String storageKey = 'mealPlans';

  /// Test seam for simulating storage write failures.
  @visibleForTesting
  static Future<void> Function(String key, Object value)? writeOverride;

  Storage get mealPlanStorage => ref.read(storageProvider);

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

  /// The single DI-provided store (P31). [writeOverride] is re-synced per
  /// access so the seam set in a test still applies to the shared instance.
  @override
  SavedPlanStore get savedPlans {
    final store = ref.read(mealSavedPlanStoreProvider);
    store.writeOverride = writeOverride;
    return store;
  }

  @override
  ({String title, String description})? get pendingPlan {
    final plan = state.plan;
    return plan == null
        ? null
        : (title: plan.title, description: plan.description);
  }

  @override
  MealPlan? planFromStoredMap(Object? value) =>
      MealPlan.fromStoredMap(value, l10n: planLocalizations);

  @override
  String get savedSuccessMessage => planLocalizations.aiMealSavedSuccess;

  @override
  String get deletedSuccessMessage => planLocalizations.aiMealDeletedSuccess;

  @override
  String get saveLogLabel => 'MealPlanViewModel.saveMealPlan';

  @override
  String get deleteLogLabel => 'MealPlanViewModel.deleteMealPlan';

  @override
  AppLocalizations get planLocalizations => ref.read(appLocalizationsProvider);

  @override
  int get planAccountEpoch => _accountEpoch;

  @override
  bool get planActionMounted => ref.mounted;

  /// Phase 5: after a successful save the plans sync to Firestore in
  /// the background. The service itself never throws and does nothing
  /// when signed out or offline, so the save stays instant.
  @override
  Future<void> Function()? get planSyncHook => () async {
        if (!ref.mounted) {
          return;
        }
        await ref.read(planSyncServiceProvider).syncPlans();
      };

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
      state = MealPlanState(
        plan: MealPlan.fromApiResponse(responseText, l10n: planLocalizations),
      );
    } catch (e) {
      if (epoch != _accountEpoch || !ref.mounted) {
        return;
      }
      AppLogger.error('MealPlanViewModel.generateMealPlan', e);
      state = MealPlanState(
        errorMessage: planLocalizations.aiMealGenerateFailed,
      );
    }
  }

  /// Drops the generated plan so a new account never sees the old one.
  void clearAccountState() {
    _accountEpoch++;
    savedPlans.invalidate();
    state = const MealPlanState();
  }

  /// Seeds the generated plan; the result page reads it back through the
  /// provider.
  void setMealPlan(MealPlan plan) {
    state = MealPlanState(plan: plan);
  }

  String _activeLanguageCode() => ref.read(localeProvider).languageCode;

  Future<bool> saveMealPlan() => savePlan();

  Future<bool> deleteMealPlan(int index) => deletePlan(index);

  List<MealPlan> getSavedMealPlans() => getSavedPlans();
}
