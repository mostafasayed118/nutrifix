import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../core/services/river_ai_service.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_strings.dart';
import '../models/workout_plan_model.dart';

class WorkoutPlanViewModel extends GetxController {
  var isLoading = false.obs;
  var workoutPlan = Rxn<WorkoutPlan>();
  var errorMessage = ''.obs;

  final RiverAiService _aiService;

  final workoutPlanStorage = GetStorage();

  WorkoutPlanViewModel({RiverAiService? aiService})
      : _aiService = aiService ?? RiverAiService();

  Future<void> generateWorkoutPlan(Map<String, String> inputs) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final responseText = await _aiService.generateText(inputs.toString());
      workoutPlan.value = WorkoutPlan.fromApiResponse(responseText);
    } catch (e) {
      errorMessage.value = AppStrings.aiWorkoutGenerateFailed;
    } finally {
      isLoading.value = false;
    }
  }

  void saveWorkoutPlan() {
    if (workoutPlan.value != null) {
      final plans = workoutPlanStorage.read<List>('workoutPlans') ?? [];
      plans.add({
        'title': workoutPlan.value!.title,
        'subtitle': workoutPlan.value!.subtitle,
        'description': workoutPlan.value!.description,
      });
      workoutPlanStorage.write('workoutPlans', plans);
      Get.snackbar(
        AppStrings.commonSuccess,
        AppStrings.aiWorkoutSavedSuccess,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
        backgroundColor: AppColor.primarySurface,
        colorText: AppColor.onPrimary,
        borderRadius: 10,
        margin: const EdgeInsets.all(10),
        isDismissible: true,
        shouldIconPulse: true,
        dismissDirection: DismissDirection.horizontal,
        icon: Icon(Icons.check, color: AppColor.onPrimary),
      );
    }
  }

  void deleteWorkoutPlan(int index) {
    final plans = workoutPlanStorage.read<List>('workoutPlans') ?? [];
    if (plans.isNotEmpty && index >= 0 && index < plans.length) {
      plans.removeAt(index);
      workoutPlanStorage.write('workoutPlans', plans);
      Get.snackbar(
        AppStrings.commonSuccess,
        AppStrings.aiWorkoutDeletedSuccess,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
        backgroundColor: AppColor.primarySurface,
        colorText: AppColor.onPrimary,
        borderRadius: 10,
        margin: const EdgeInsets.all(10),
        isDismissible: true,
        shouldIconPulse: true,
        dismissDirection: DismissDirection.horizontal,
        icon: Icon(Icons.check, color: AppColor.onPrimary),
      );
    }
  }

  List<WorkoutPlan> getSavedWorkoutPlans() {
    final plans = workoutPlanStorage.read<List>('workoutPlans') ?? [];
    return plans
        .map(
          (plan) => WorkoutPlan(
            title: plan['title'],
            subtitle: plan['subtitle'],
            description: plan['description'],
          ),
        )
        .toList();
  }
}
