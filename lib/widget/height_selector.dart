import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/controller/bmi_controller.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:syncfusion_flutter_sliders/sliders.dart';

class HeightSelector extends ConsumerWidget {
  const HeightSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final BmiState bmi = ref.watch(bmiProvider);
    final BMIController controller = ref.read(bmiProvider.notifier);
    final l10n = AppLocalizations.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: context.appColors.white,
          boxShadow: [
            BoxShadow(
              color: context.appColors.primaryColor1,
              blurRadius: 2,
              offset: const Offset(0, 0.5),
              spreadRadius: 0.5,
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  l10n.bmiHeightCm,
                  style:
                      TextStyle(fontSize: 15, color: context.appColors.black),
                ),
              ],
            ),
            // The value is always visible so Light and Dark cannot disagree
            // about a slider whose handle is off-screen.
            Text(
              '${bmi.height.round()}',
              key: const ValueKey<String>('bmi-height-value'),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: context.appColors.primaryText,
              ),
            ),
            Expanded(
              child: SfSlider.vertical(
                min: 50,
                max: 250,
                value: bmi.height,
                interval: 25,
                showTicks: true,
                showLabels: true,
                enableTooltip: true,
                minorTicksPerInterval: 5,
                activeColor: context.appColors.primaryColor1,
                inactiveColor:
                    context.appColors.primaryColor1.withValues(alpha: 0.3),
                onChanged: (dynamic value) {
                  controller.setHeight((value as num).toDouble());
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
