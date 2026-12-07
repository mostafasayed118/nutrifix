import 'package:nutrifix/core/ai/ai_plan_messenger.dart';
import 'package:nutrifix/core/ai/saved_plan_store.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/core/utils/app_strings.dart';

/// Shared save/delete/read behavior of the meal and workout plan view models.
///
/// [T] is the stored plan type. The concrete view model supplies its store,
/// pending plan, stored-map parser, copy and log labels; its public methods
/// stay unchanged and delegate here.
mixin SavedPlanActions<T> {
  /// The store of the pipeline, rebuilt per call so test overrides apply.
  SavedPlanStore get savedPlans;

  /// The generated plan waiting to be saved, or null when there is none.
  ({String title, String description})? get pendingPlan;

  /// Parses one stored entry into [T]; malformed entries return null.
  T? planFromStoredMap(Object? value);

  String get savedSuccessMessage;
  String get deletedSuccessMessage;
  String get saveLogLabel;
  String get deleteLogLabel;

  Future<bool> savePlan() async {
    final plan = pendingPlan;
    if (plan == null) {
      return false;
    }
    final store = savedPlans;
    if (store.contains(title: plan.title, description: plan.description)) {
      showPlanSavedSnackBar(savedSuccessMessage);
      return true;
    }
    try {
      await store.save(title: plan.title, description: plan.description);
    } catch (error) {
      AppLogger.error(saveLogLabel, error);
      showPlanFailureSnackBar(AppStrings.aiSaveFailed);
      return false;
    }
    showPlanSavedSnackBar(savedSuccessMessage);
    return true;
  }

  Future<bool> deletePlan(int index) async {
    final store = savedPlans;
    if (index < 0 || index >= store.read().length) {
      return false;
    }
    try {
      await store.deleteAt(index);
    } catch (error) {
      AppLogger.error(deleteLogLabel, error);
      showPlanFailureSnackBar(AppStrings.aiDeleteFailed);
      return false;
    }
    showPlanSavedSnackBar(deletedSuccessMessage);
    return true;
  }

  List<T> getSavedPlans() {
    return savedPlans.read().map(planFromStoredMap).whereType<T>().toList();
  }
}
