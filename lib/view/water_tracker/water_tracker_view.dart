import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrifix/core/controller/water_controller.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

class WaterTrackerView extends ConsumerWidget {
  const WaterTrackerView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    ref.watch(waterProvider);
    final WaterController controller = ref.read(waterProvider.notifier);

    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: appBar(
        centerTitle: false,
        leading: IconButton(
          tooltip: l10n.back,
          icon: Icon(Icons.arrow_back, color: AppColor.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: appBarTitle(l10n.waterTracker, fontFamily: null),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.waterLiters(controller.litersValue.toStringAsFixed(1)),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColor.primaryText,
                fontSize: 36,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.waterGoal(
                controller.goalLitersValue.toStringAsFixed(1),
              ),
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColor.gray, fontSize: 14),
            ),
            const SizedBox(height: 16),
            ClipRRect(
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
