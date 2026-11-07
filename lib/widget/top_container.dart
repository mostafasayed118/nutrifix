import 'package:fitness_workout_app_1/core/controller/medicine_controller.dart';
import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
          padding: EdgeInsets.only(bottom: (MediaQuery.of(context).size.height * 0.01)),
          child: Text(
            AppStrings.worryLess,
            textAlign: TextAlign.start,
            style: TextStyle(
              color: AppColor.primaryText,
              fontSize: Responsive.of(context).resolveFontSize(18),
              fontWeight: FontWeight.w700,
              fontFamily: AppStrings.fontFamilyPoppins,
            ),
          ),
        ),
        Container(
          alignment: Alignment.topLeft,
          padding: EdgeInsets.only(bottom: (MediaQuery.of(context).size.height * 0.01)),
          child: Text(
            AppStrings.welcomeToDailyDose,
            style: TextStyle(
              color: AppColor.primaryColor4,
              fontSize: Responsive.of(context).resolveFontSize(13),
              fontWeight: FontWeight.w500,
              fontFamily: AppStrings.fontFamilyPoppins,
            ),
          ),
        ),
        SizedBox(height: (MediaQuery.of(context).size.height * 0.02)),
        //lets show number of saved medicines from shared preferences
        Obx(
          () => Container(
            alignment: Alignment.center,
            padding: EdgeInsets.only(bottom: (MediaQuery.of(context).size.height * 0.01)),
            child: Text(
              medicineController.medicines.length.toString(),
              style: TextStyle(
                color: AppColor.primaryText,
                fontSize: Responsive.of(context).resolveFontSize(18),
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
