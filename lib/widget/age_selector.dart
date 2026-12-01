import 'package:nutrifix/core/controller/bmi_controller.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/widget/sec_btn.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AgeSelector extends StatelessWidget {
  const AgeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final bmiConroller = Get.find<BMIController>();
    // The card is 160 tall by design; accessibility text scales need room for
    // the 32px number and the +- row.
    final double textScale = MediaQuery.textScalerOf(context).scale(1.0);
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: AppColor.white,
        boxShadow: [
          BoxShadow(
            color: AppColor.primaryColor1,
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
              Obx(
                () => Text(
                  "${bmiConroller.age.value}",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColor.black,
                  ),
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SecBtn(
                onPress: () {
                  bmiConroller.age.value++;
                },
                icon: Icons.add,
              ),
              SecBtn(
                onPress: () {
                  bmiConroller.age.value--;
                },
                icon: Icons.minimize,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
