import 'package:fitness_workout_app_1/core/controller/medicine_controller.dart';
import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';
import 'package:fitness_workout_app_1/core/utils/responsive.dart';

class TopContainer extends StatelessWidget {
  const TopContainer({super.key});

  @override
  Widget build(BuildContext context) {
    final MedicineController medicineController =
        Get.find<MedicineController>();
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Container(
          alignment: Alignment.topLeft,
          padding: EdgeInsets.only(bottom: 1.height),
          child: Text(
            AppStrings.worryLess,
            textAlign: TextAlign.start,
            style: TextStyle(
              color: AppColor.primaryText,
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              fontFamily: AppStrings.fontFamilyPoppins,
            ),
          ),
        ),
        Container(
          alignment: Alignment.topLeft,
          padding: EdgeInsets.only(bottom: 1.height),
          child: Text(
            AppStrings.welcomeToDailyDose,
            style: TextStyle(
              color: AppColor.primaryColor4,
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
              fontFamily: AppStrings.fontFamilyPoppins,
            ),
          ),
        ),
        SizedBox(height: 2.height),
        //lets show number of saved medicines from shared preferences
        Obx(
          () => Container(
            alignment: Alignment.center,
            padding: EdgeInsets.only(bottom: 1.height),
            child: Text(
              medicineController.medicines.length.toString(),
              style: TextStyle(
                color: AppColor.primaryText,
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                fontFamily: AppStrings.fontFamilyPoppins,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
