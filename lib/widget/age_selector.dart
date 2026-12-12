import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/controller/bmi_controller.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/widget/secondary_button.dart';

class AgeSelector extends ConsumerWidget {
  const AgeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final BmiState bmi = ref.watch(bmiProvider);
    final BMIController controller = ref.read(bmiProvider.notifier);
    // The card is 160 tall by design; accessibility text scales need room for
    // the 32px number and the +- row.
    final double textScale = MediaQuery.textScalerOf(context).scale(1.0);
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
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
      height: 160 + (textScale - 1).clamp(0.0, 1.0) * 90,
      child: Column(
        children: [
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "${bmi.age}",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: context.appColors.black,
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SecondaryButton(
                  onPress: controller.incrementAge, icon: Icons.add),
              SecondaryButton(
                  onPress: controller.decrementAge, icon: Icons.minimize),
            ],
          ),
        ],
      ),
    );
  }
}
