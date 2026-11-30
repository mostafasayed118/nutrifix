import 'package:get/get.dart';

import '../../core/cache/cache_helper.dart';
import '../../core/controller/bmi_controller.dart';
import '../../core/controller/medicine_controller.dart';
import '../../core/controller/water_controller.dart';
import '../../core/data/repositories/authentication_repository.dart';
import '../../core/data/repositories/profile_sync_service.dart';
import '../../core/data/repositories/user_profile_repository.dart';
import '../../core/settings/locale_controller.dart';
import '../../core/settings/theme_controller.dart';
import '../../river_meal/new/viewmodels/meal_plan_viewmodel.dart';
import '../../river_workout/new/viewmodels/workout_plan_viewmodel.dart';
import '../../view/reminder/new_entry/new_entry_controller.dart';

/// Registers every application-level dependency exactly once.
///
/// Idempotent: `main()` calls it after Firebase starts and `MyApp` calls it
/// again so widget tests that pump the app get the same container.
void registerAppDependencies() {
  if (!Get.isRegistered<CacheHelper>()) {
    Get.put(CacheHelper());
  }
  if (!Get.isRegistered<BMIController>()) {
    Get.put(BMIController());
  }
  if (!Get.isRegistered<WaterController>()) {
    Get.put(WaterController());
  }
  if (!Get.isRegistered<MedicineController>()) {
    Get.put(MedicineController());
  }
  if (!Get.isRegistered<AuthenticationRepository>()) {
    Get.put(AuthenticationRepository());
  }
  if (!Get.isRegistered<UserProfileRepository>()) {
    Get.put(UserProfileRepository());
  }
  if (!Get.isRegistered<ProfileSyncService>()) {
    Get.put(ProfileSyncService());
  }
  if (!Get.isRegistered<LocaleController>()) {
    Get.put(LocaleController());
  }
  if (!Get.isRegistered<ThemeController>()) {
    Get.put(ThemeController());
  }
  if (!Get.isRegistered<WorkoutPlanViewModel>()) {
    Get.lazyPut<WorkoutPlanViewModel>(
      () => WorkoutPlanViewModel(),
      fenix: true,
    );
  }
  if (!Get.isRegistered<MealPlanViewModel>()) {
    Get.lazyPut<MealPlanViewModel>(
      () => MealPlanViewModel(),
      fenix: true,
    );
  }
  // `NewEntryPage.dispose` deletes this controller, so it has to be
  // re-creatable for the next visit to the reminder form.
  if (!Get.isRegistered<NewEntryController>()) {
    Get.lazyPut<NewEntryController>(
      () => NewEntryController(),
      fenix: true,
    );
  }
}
