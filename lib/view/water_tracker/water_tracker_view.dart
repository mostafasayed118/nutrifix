import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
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
      backgroundColor: context.appColors.backgroundColor,
      appBar: context.appBar(
        centerTitle: false,
        leading: IconButton(
          tooltip: l10n.back,
          icon: Icon(Icons.arrow_back, color: context.appColors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: context.appBarTitle(l10n.waterTracker, fontFamily: null),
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
                color: context.appColors.primaryText,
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
              style: TextStyle(color: context.appColors.gray, fontSize: 14),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: controller.progress,
                minHeight: 12,
                backgroundColor: context.appColors.secondaryColor2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  context.appColors.primaryColor1,
                ),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () =>
                  controller.addMilliliters(WaterController.glassMl),
              style: ElevatedButton.styleFrom(
                backgroundColor: context.appColors.primarySurface,
                foregroundColor: context.appColors.onPrimary,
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
                backgroundColor: context.appColors.white,
                foregroundColor: context.appColors.primaryText,
                minimumSize: const Size.fromHeight(50),
              ),
              child: Text(l10n.waterRemoveGlass),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: controller.resetToday,
              child: Text(
                l10n.reset,
                style: TextStyle(color: context.appColors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
