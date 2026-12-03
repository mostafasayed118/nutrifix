import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';

import '../../core/controller/medicine_controller.dart';
import '../../core/controller/water_controller.dart';
import '../../core/settings/account_data_scope.dart';
import '../../core/settings/ai_consent.dart';
import '../../core/settings/local_profile.dart';
import '../../notification/local_notification_service.dart';
import '../../river_calories/new/viewmodels/nutrition_controller.dart';
import '../../river_meal/new/viewmodels/meal_plan_viewmodel.dart';
import '../../river_workout/new/viewmodels/workout_plan_viewmodel.dart';
import '../../view/home/daily_target_store.dart';
import '../../view/meal_planner/meal_schedule_store.dart';
import '../../view/photo_progress/progress_photo_store.dart';
import '../../view/sleep_tracker/sleep_alarm_store.dart';
import '../../view/workout_tracker/workout_schedule_store.dart';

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
      // Medicines live in `SharedPreferences`, not in `GetStorage`;
      // `UserDataReset` removes that key explicitly, so only the in-memory copy
      // is cleared here.
      storageKeys: const <String>{},
      clearMemory: () async {
        if (Get.isRegistered<MedicineController>()) {
          Get.find<MedicineController>().medicines.clear();
        }
      },
    ),
    AccountDataScope(
      name: 'progress photos',
      storageKeys: const <String>{ProgressPhotoStore.storageKey},
      clearMemory: () async {
        ProgressPhotoStore.clear();
      },
    ),
    AccountDataScope(
      name: 'workout schedule',
      storageKeys: const <String>{WorkoutScheduleStore.storageKey},
      clearMemory: () async {
        WorkoutScheduleStore.clear();
      },
    ),
    AccountDataScope(
      name: 'meal schedule',
      storageKeys: const <String>{MealScheduleStore.storageKey},
      clearMemory: () async {
        MealScheduleStore.clear();
      },
    ),
    AccountDataScope(
      name: 'sleep alarms',
      storageKeys: const <String>{SleepAlarmStore.storageKey},
      clearMemory: () async {
        SleepAlarmStore.clear();
      },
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
        if (Get.isRegistered<WorkoutPlanViewModel>()) {
          Get.find<WorkoutPlanViewModel>().clearAccountState();
        }
      },
    ),
    AccountDataScope(
      name: 'meal plans',
      storageKeys: const <String>{MealPlanViewModel.storageKey},
      clearMemory: () async {
        if (Get.isRegistered<MealPlanViewModel>()) {
          Get.find<MealPlanViewModel>().clearAccountState();
        }
      },
    ),
    AccountDataScope(
      name: 'nutrition requests',
      storageKeys: const <String>{NutritionControllerNew.requestsStorageKey},
      clearMemory: () async {
        if (Get.isRegistered<NutritionControllerNew>()) {
          Get.find<NutritionControllerNew>().clearAccountState();
        }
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
      storageKeys: const <String>{},
      clearMemory: () async => LocalNotificationService.clearHistory(),
    ),
  ]);

  _registered = true;
}
