import 'package:fitness_workout_app_1/core/controller/water_controller.dart';
import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WaterTrackerView extends StatelessWidget {
  const WaterTrackerView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final WaterController controller = Get.isRegistered<WaterController>()
        ? Get.find<WaterController>()
        : Get.put(WaterController());

    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        elevation: 0,
        leading: IconButton(
          tooltip: l10n.back,
          icon: Icon(Icons.arrow_back, color: AppColor.black),
          onPressed: () => Get.back(),
        ),
        title: Text(
          l10n.waterTracker,
          style: TextStyle(
            color: AppColor.black,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Obx(
              () => Text(
                controller.litersText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColor.primaryText,
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.waterGoal('2.0'),
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColor.gray, fontSize: 14),
            ),
            const SizedBox(height: 16),
            Obx(
              () => ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: controller.progress,
                  minHeight: 12,
                  backgroundColor: AppColor.secondaryColor2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColor.primaryColor1,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () =>
                  controller.addMilliliters(WaterController.glassMl),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primarySurface,
                foregroundColor: AppColor.onPrimary,
                minimumSize: const Size.fromHeight(50),
              ),
              child: Text(
                l10n.waterAddGlass,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: controller.decrementWaterIntake,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.white,
                foregroundColor: AppColor.primaryText,
                minimumSize: const Size.fromHeight(50),
              ),
              child: Text(l10n.waterRemoveGlass),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: controller.resetToday,
              child: Text(
                l10n.reset,
                style: TextStyle(color: AppColor.red),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
