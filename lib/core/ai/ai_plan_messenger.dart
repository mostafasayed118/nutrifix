import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/app_colors.dart';
import '../utils/app_strings.dart';

/// Confirms a saved or deleted plan.
void showPlanSavedSnackBar(String message) {
  Get.snackbar(
    AppStrings.commonSuccess,
    message,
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

/// Reports a failed save or delete.
void showPlanFailureSnackBar(String message) {
  Get.snackbar(
    AppStrings.commonError,
    message,
    snackPosition: SnackPosition.BOTTOM,
    duration: const Duration(seconds: 3),
    backgroundColor: AppColor.red,
    colorText: AppColor.onPrimary,
    borderRadius: 10,
    margin: const EdgeInsets.all(10),
    isDismissible: true,
    shouldIconPulse: true,
    dismissDirection: DismissDirection.horizontal,
    icon: Icon(Icons.error, color: AppColor.onPrimary),
  );
}
