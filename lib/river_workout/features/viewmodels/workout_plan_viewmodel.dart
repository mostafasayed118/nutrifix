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

/// The one workout-plan store per container (P31): a single instance so
/// its generation guard is shared by every operation, instead of a fresh
/// store per getter.
final Provider<SavedPlanStore> workoutSavedPlanStoreProvider =
    Provider<SavedPlanStore>(
  (ref) => SavedPlanStore(
    storageKey: WorkoutPlanViewModel.storageKey,
    storage: ref.watch(storageProvider),
  ),
  name: 'workoutSavedPlanStore',
);

class WorkoutPlanViewModel extends Notifier<WorkoutPlanState>
    with SavedPlanActions<WorkoutPlan> {
  static const String storageKey = 'workoutPlans';

  /// Test seam for simulating storage write failures.
  @visibleForTesting
  static Future<void> Function(String key, Object value)? writeOverride;

  Storage get workoutPlanStorage => ref.read(storageProvider);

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

  /// The single DI-provided store (P31). [writeOverride] is re-synced per
  /// access so the seam set in a test still applies to the shared instance.
  @override
  SavedPlanStore get savedPlans {
    final store = ref.read(workoutSavedPlanStoreProvider);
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
  WorkoutPlan? planFromStoredMap(Object? value) =>
      WorkoutPlan.fromStoredMap(value, l10n: planLocalizations);

  @override
  String get savedSuccessMessage => planLocalizations.aiWorkoutSavedSuccess;

  @override
  String get deletedSuccessMessage => planLocalizations.aiWorkoutDeletedSuccess;

  @override
  String get saveLogLabel => 'WorkoutPlanViewModel.saveWorkoutPlan';

  @override
  String get deleteLogLabel => 'WorkoutPlanViewModel.deleteWorkoutPlan';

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
        plan:
            WorkoutPlan.fromApiResponse(responseText, l10n: planLocalizations),
      );
    } catch (e) {
      if (epoch != _accountEpoch || !ref.mounted) {
        return;
      }
      AppLogger.error('WorkoutPlanViewModel.generateWorkoutPlan', e);
      state = WorkoutPlanState(
        errorMessage: planLocalizations.aiWorkoutGenerateFailed,
      );
    }
  }

  /// Drops the generated plan so a new account never sees the old one.
  void clearAccountState() {
    _accountEpoch++;
    savedPlans.invalidate();
    state = const WorkoutPlanState();
  }

  /// Seeds the generated plan; the result page reads it back through the
  /// provider.
  void setWorkoutPlan(WorkoutPlan plan) {
    state = WorkoutPlanState(plan: plan);
  }

  String _activeLanguageCode() => ref.read(localeProvider).languageCode;

  Future<bool> saveWorkoutPlan() => savePlan();

  Future<bool> deleteWorkoutPlan(int index) => deletePlan(index);

  List<WorkoutPlan> getSavedWorkoutPlans() => getSavedPlans();
}
