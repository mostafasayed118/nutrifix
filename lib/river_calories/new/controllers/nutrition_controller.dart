import 'package:fitness_workout_app_1/river_calories/new/views/nutrition_view.dart';
import 'package:fitness_workout_app_1/river_calories/new/widgets/error_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/settings/ai_consent.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';
import '../models/nutrition_model.dart';
import '../services/nutrition_ai_service.dart';

class NutritionControllerNew extends GetxController {
  var isLoading = false.obs;
  var nutritionData = NutritionModelNew().obs;
  var savedRequests = <NutritionModelNew>[].obs;
  final ImagePicker _picker = ImagePicker();

  // Capture image using camera
  void captureImage() async {
    final ctx = Get.context;
    if (ctx == null || !await AiConsent.ensureAccepted(ctx)) return;
    final pickedFile = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1280,
      imageQuality: 75,
    );
    if (pickedFile != null) {
      _getNutritionValues(pickedFile);
    } else {
      Get.snackbar(
        AppStrings.commonError,
        AppStrings.aiCaloriesNoImageSelected,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColor.red,
        colorText: AppColor.onPrimary,
        duration: const Duration(seconds: 4),
        isDismissible: true,
        shouldIconPulse: true,
        borderRadius: 15,
        dismissDirection: DismissDirection.horizontal,
        margin: const EdgeInsets.all(20),
        animationDuration: const Duration(seconds: 1),
        forwardAnimationCurve: Curves.easeOutBack,
        icon: Icon(Icons.error, color: AppColor.onPrimary, size: 30),
      );
    }
  }

  // Load image from gallery
  void loadImage() async {
    final ctx = Get.context;
    if (ctx == null || !await AiConsent.ensureAccepted(ctx)) return;
    final pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1280,
      imageQuality: 75,
    );
    if (pickedFile != null) {
      _getNutritionValues(pickedFile);
    } else {
      Get.snackbar(
        AppStrings.commonError,
        AppStrings.aiCaloriesNoImageSelected,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColor.red,
        colorText: AppColor.onPrimary,
        duration: const Duration(seconds: 4),
        isDismissible: true,
        shouldIconPulse: true,
        borderRadius: 15,
        dismissDirection: DismissDirection.horizontal,
        margin: const EdgeInsets.all(20),
        animationDuration: const Duration(seconds: 1),
        forwardAnimationCurve: Curves.easeOutBack,
        icon: Icon(Icons.error, color: AppColor.onPrimary, size: 30),
      );
    }
  }

  // Get nutrition values from River API
  void _getNutritionValues(XFile file) async {
    isLoading(true);
    try {
      var result = await NutritionAiService().getNutritionValues(file);
      nutritionData.value = NutritionModelNew.fromMap(result);
      isLoading(false);
      Get.to(() => NutritionViewNew());
    } catch (e) {
      debugPrint('Nutrition analysis failed: $e');
      isLoading(false);
      Get.dialog(
        ErrorDialogNew(
          message: AppStrings.aiCaloriesAnalysisFailed,
        ),
      );
    }
  }

  // Save request
  void saveRequest() {
    savedRequests.add(nutritionData.value);
    Get.snackbar(
      AppStrings.commonSuccess,
      AppStrings.aiCaloriesRequestSaved,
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

  // Delete request
  void deleteRequest(int index) {
    savedRequests.removeAt(index);
    Get.snackbar(
      AppStrings.commonSuccess,
      AppStrings.aiCaloriesRequestDeleted,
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
