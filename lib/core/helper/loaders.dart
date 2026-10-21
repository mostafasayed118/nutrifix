import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TLoaders {
  static hideSnackBar() =>
      ScaffoldMessenger.of(Get.context!).hideCurrentSnackBar();

  static customToast({required message}) {
    ScaffoldMessenger.of(Get.context!).showSnackBar(
      SnackBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        duration: const Duration(seconds: 3),
        content: Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.symmetric(horizontal: 30),
          decoration: BoxDecoration(
            color: AppColor.black,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(message, style: TextStyle(color: AppColor.white)),
        ),
      ),
    );
  }

  static successSnackBar({required title, message = '', duration = 3}) {
    Get.snackbar(
      title,
      message,
      backgroundColor: AppColor.primarySurface,
      colorText: AppColor.onPrimarySurface,
      duration: Duration(seconds: duration),
      isDismissible: true,
      shouldIconPulse: true,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(10),
      icon: Icon(Icons.check, color: AppColor.onPrimarySurface),
    );
  }

  static warningSnackBar({required title, message = ''}) {
    Get.snackbar(
      title,
      message,
      backgroundColor: AppColor.warning,
      colorText: AppColor.onStatus,
      duration: const Duration(seconds: 3),
      isDismissible: true,
      shouldIconPulse: true,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(20),
      icon: Icon(Icons.warning, color: AppColor.onStatus),
    );
  }

  static errorSnackNar({required title, message = ''}) {
    Get.snackbar(
      title,
      message,
      backgroundColor: AppColor.danger,
      colorText: AppColor.onStatus,
      duration: const Duration(seconds: 3),
      isDismissible: true,
      shouldIconPulse: true,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(20),
      icon: Icon(Icons.error, color: AppColor.onStatus),
    );
  }
}
