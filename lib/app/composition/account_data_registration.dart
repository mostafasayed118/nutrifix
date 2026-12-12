import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nutrifix/core/controller/medicine_controller.dart';
import 'package:nutrifix/core/controller/water_controller.dart';
import 'package:nutrifix/core/settings/account_data_scope.dart';
import 'package:nutrifix/core/settings/ai_consent.dart';
import 'package:nutrifix/core/settings/local_profile.dart';
import 'package:nutrifix/core/settings/manual_health_store.dart';
import 'package:nutrifix/notification/notification_history_store.dart';
import 'package:nutrifix/river_calories/features/viewmodels/nutrition_controller.dart';
import 'package:nutrifix/river_meal/features/viewmodels/meal_plan_viewmodel.dart';
import 'package:nutrifix/river_workout/features/viewmodels/workout_plan_viewmodel.dart';
import 'package:nutrifix/view/home/daily_target_store.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_repository.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_store.dart';
import 'package:nutrifix/view/photo_progress/progress_photo_repository.dart';
import 'package:nutrifix/view/photo_progress/progress_photo_store.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_alarm_repository.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_alarm_store.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_repository.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_store.dart';

bool _registered = false;

/// Declares every feature that owns account-scoped data.
///
/// This is the composition root: it is the one place allowed to know both
/// `core` and the feature folders. `main()` calls it before the first frame and
/// `MyApp.initState` calls it again on hot restart, while tests reset the
/// registry between cases, so it re-registers whenever the registry is empty.
///
/// [container] is only needed for the scopes whose state lives in Riverpod.
void registerAccountDataScopes({ProviderContainer? container}) {
  if (_registered && AccountDataRegistry.scopes.isNotEmpty) {
    return;
  }

  AccountDataRegistry.registerAll(<AccountDataScope>[
    const AccountDataScope(
      name: 'profile',
      storageKeys: <String>{LocalProfile.storageKey},
    ),
    AccountDataScope(
      name: 'medicines',
      // Medicines live in `SharedPreferences`, not in `AppStorage`;
      // `UserDataReset` removes that key explicitly, so only the in-memory copy
      // is cleared here.
      storageKeys: const <String>{},
      clearMemory: () async {
        container?.read(medicineProvider.notifier).clearAccountState();
      },
    ),
    AccountDataScope(
      name: 'progress photos',
      storageKeys: const <String>{ProgressPhotoRepository.defaultStorageKey},
      clearMemory: () async {
        ProgressPhotoStore.instance.clear();
      },
    ),
    AccountDataScope(
      name: 'workout schedule',
      storageKeys: const <String>{WorkoutScheduleRepository.defaultStorageKey},
      clearMemory: () async {
        WorkoutScheduleStore.instance.clear();
      },
    ),
    AccountDataScope(
      name: 'meal schedule',
      storageKeys: const <String>{MealScheduleRepository.defaultStorageKey},
      clearMemory: () async {
        MealScheduleStore.instance.clear();
      },
    ),
    AccountDataScope(
      name: 'sleep alarms',
      storageKeys: const <String>{SleepAlarmRepository.defaultStorageKey},
      clearMemory: () async {
        SleepAlarmStore.instance.clear();
      },
    ),
    const AccountDataScope(
      name: 'manual health entries',
      storageKeys: <String>{ManualHealthStore.key},
    ),
    AccountDataScope(
      name: 'daily targets',
      storageKeys: const <String>{DailyTargetStore.storageKey},
      clearMemory: () async {
        DailyTargetStore.clear();
      },
    ),
    const AccountDataScope(
      name: 'ai consent',
      storageKeys: <String>{AiConsent.storageKey},
    ),
    AccountDataScope(
      name: 'workout plans',
      storageKeys: const <String>{WorkoutPlanViewModel.storageKey},
      clearMemory: () async {
        container?.read(workoutPlanProvider.notifier).clearAccountState();
      },
    ),
    AccountDataScope(
      name: 'meal plans',
      storageKeys: const <String>{MealPlanViewModel.storageKey},
      clearMemory: () async {
        container?.read(mealPlanProvider.notifier).clearAccountState();
      },
    ),
    AccountDataScope(
      name: 'nutrition requests',
      storageKeys: const <String>{NutritionControllerNew.requestsStorageKey},
      clearMemory: () async {
        container?.read(nutritionProvider.notifier).clearAccountState();
      },
    ),
    AccountDataScope(
      name: 'water',
      storageKeys: const <String>{},
      clearMemory: () async {
        container?.read(waterProvider.notifier).resetToday();
      },
    ),
    AccountDataScope(
      name: 'notifications',
      storageKeys: const <String>{NotificationHistoryStore.storageKey},
      clearMemory: () async {
        NotificationHistoryStore.clearMemory();
      },
    ),
  ]);

  _registered = true;
}
