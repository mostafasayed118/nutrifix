import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../core/services/river_ai_service.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';
import '../models/meal_plan_model.dart';

// ViewModel to handle the business logic for meal plan generation
class MealPlanViewModel extends GetxController {
  var isLoading = false.obs;
  var mealPlans = Rxn<MealPlan>();
  var errorMessage = ''.obs;

  final mealPlanStorage = GetStorage();

  final RiverAiService _aiService;

  MealPlanViewModel({RiverAiService? aiService})
      : _aiService = aiService ?? RiverAiService();

  Future<void> generateMealPlan(Map<String, String> inputs) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final responseText = await _aiService.generateText(inputs.toString());
      mealPlans.value = MealPlan.fromApiResponse(responseText);
    } catch (e) {
      errorMessage.value = AppStrings.aiMealGenerateFailed;
    } finally {
      isLoading.value = false;
    }
  }

  void saveMealPlan() {
    if (mealPlans.value != null) {
      final plans = mealPlanStorage.read<List>('mealPlans') ?? [];
      plans.add({
        'title': mealPlans.value!.title,
        'subtitle': mealPlans.value!.subtitle,
        'description': mealPlans.value!.description,
      });
      mealPlanStorage.write('mealPlans', plans);
      Get.snackbar(
        AppStrings.commonSuccess,
        AppStrings.aiMealSavedSuccess,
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

  void deleteMealPlan(int index) {
    final plans = mealPlanStorage.read<List>('mealPlans') ?? [];
    if (plans.isNotEmpty && index >= 0 && index < plans.length) {
      plans.removeAt(index);
      mealPlanStorage.write('mealPlans', plans);
      Get.snackbar(
        AppStrings.commonSuccess,
        AppStrings.aiMealDeletedSuccess,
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

  List<MealPlan> getSavedMealPlans() {
    final plans = mealPlanStorage.read<List>('mealPlans') ?? [];
    return plans
        .map(
          (plan) => MealPlan(
            title: plan['title'],
            subtitle: plan['subtitle'],
            description: plan['description'],
          ),
        )
        .toList();
  }
}
