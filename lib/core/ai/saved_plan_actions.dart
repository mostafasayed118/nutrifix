import 'dart:async';

import 'package:nutrifix/core/ai/ai_plan_messenger.dart';
import 'package:nutrifix/core/ai/saved_plan_store.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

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

  /// The generated localizations of the current locale, owned by the
  /// concrete view model.
  AppLocalizations get planLocalizations;
  String get saveLogLabel;
  String get deleteLogLabel;

  /// Account epoch of the owning view model; bumped on logout so a save or
  /// delete that finishes afterwards does not report success into the next
  /// account. Defaults keep non-Riverpod implementers compiling.
  int get planAccountEpoch => 0;

  /// Whether the owning view model is still mounted.
  bool get planActionMounted => true;

  /// Background plan sync (Phase 5) fired after a successful save so a
  /// signed-in user with network gets the new plan backed up without
  /// ever blocking the save itself. Null keeps non-Riverpod
  /// implementers (and tests that do not care) inert.
  Future<void> Function()? get planSyncHook => null;

  void _firePlanSync() {
    final hook = planSyncHook;
    if (hook == null) {
      return;
    }
    unawaited(() async {
      try {
        await hook();
      } catch (error) {
        AppLogger.error('SavedPlanActions.planSync', error);
      }
    }());
  }

  Future<bool> savePlan() async {
    final plan = pendingPlan;
    if (plan == null) {
      return false;
    }
    final epoch = planAccountEpoch;
    final store = savedPlans;
    if (store.contains(title: plan.title, description: plan.description)) {
      // Already saved locally: still fire the sync so a plan whose
      // earlier push failed gets retried.
      _firePlanSync();
      showPlanSavedSnackBar(savedSuccessMessage, l10n: planLocalizations);
      return true;
    }
    try {
      await store.save(title: plan.title, description: plan.description);
    } catch (error) {
      if (epoch != planAccountEpoch || !planActionMounted) {
        return false;
      }
      AppLogger.error(saveLogLabel, error);
      showPlanFailureSnackBar(planLocalizations.aiSaveFailed,
          l10n: planLocalizations);
      return false;
    }
    if (epoch != planAccountEpoch || !planActionMounted) {
      return false;
    }
    _firePlanSync();
    showPlanSavedSnackBar(savedSuccessMessage, l10n: planLocalizations);
    return true;
  }

  Future<bool> deletePlan(int index) async {
    final epoch = planAccountEpoch;
    final store = savedPlans;
    if (index < 0 || index >= store.read().length) {
      return false;
    }
    try {
      await store.deleteAt(index);
    } catch (error) {
      if (epoch != planAccountEpoch || !planActionMounted) {
        return false;
      }
      AppLogger.error(deleteLogLabel, error);
      showPlanFailureSnackBar(planLocalizations.aiDeleteFailed,
          l10n: planLocalizations);
      return false;
    }
    if (epoch != planAccountEpoch || !planActionMounted) {
      return false;
    }
    // Propagate the deletion promptly while local plans remain. When
    // the last plan is deleted the local set is empty and the sync
    // would adopt the remote copy back, so deletion of the final plan
    // only propagates through the local-wins push of a later save.
    if (store.read().isNotEmpty) {
      _firePlanSync();
    }
    showPlanSavedSnackBar(deletedSuccessMessage, l10n: planLocalizations);
    return true;
  }

  List<T> getSavedPlans() {
    return savedPlans.read().map(planFromStoredMap).whereType<T>().toList();
  }
}
