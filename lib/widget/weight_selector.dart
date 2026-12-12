import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/controller/bmi_controller.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/widget/secondary_button.dart';

class WeightSelector extends ConsumerWidget {
  const WeightSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final BmiState bmi = ref.watch(bmiProvider);
    final BMIController controller = ref.read(bmiProvider.notifier);
    return Container(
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
      height: 160,
      child: Column(
        children: [
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "${bmi.weight}",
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
                  onPress: controller.incrementWeight, icon: Icons.add),
              SecondaryButton(
                  onPress: controller.decrementWeight, icon: Icons.minimize),
            ],
          ),
        ],
      ),
    );
  }
}
