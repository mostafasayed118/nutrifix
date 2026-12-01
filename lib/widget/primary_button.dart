import 'package:nutrifix/core/controller/bmi_controller.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PrimaryButton extends StatelessWidget {
  final IconData icon;
  final String btnName;
  final VoidCallback onPress;
  const PrimaryButton({
    super.key,
    required this.icon,
    required this.btnName,
    required this.onPress,
  });

  @override
  Widget build(BuildContext context) {
    final bmiConroller = Get.find<BMIController>();
    // 50px is the design height; enlarged text needs the extra room or the row
    // clips the label.
    final double textScale = MediaQuery.textScalerOf(context).scale(1.0);
    return Expanded(
      child: InkWell(
        onTap: onPress,
        child: Obx(
          () => Container(
            height: 50 + (textScale - 1).clamp(0.0, 1.0) * 34,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppColor.primaryColor1,
                  blurRadius: 2,
                  offset: const Offset(0, 0.5),
                  spreadRadius: 0.5,
                ),
              ],
              color: bmiConroller.gender.value == btnName
                  ? AppColor.primarySurface
                  : AppColor.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: bmiConroller.gender.value == btnName
                      ? AppColor.onPrimary
                      : AppColor.black,
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    btnName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      color: bmiConroller.gender.value == btnName
                          ? AppColor.onPrimary
                          : AppColor.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
