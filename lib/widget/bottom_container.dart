import 'package:fitness_workout_app_1/core/controller/medicine_controller.dart';
import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/widget/medicine_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';
import 'package:fitness_workout_app_1/core/utils/responsive.dart';

class BottomContainer extends StatelessWidget {
  const BottomContainer({super.key});

  @override
  Widget build(BuildContext context) {
    final MedicineController medicineController =
        Get.find<MedicineController>();

    return Obx(
      () {
        final medicines = medicineController.medicines;
        if (medicines.isEmpty) {
          return Center(
            child: Text(
              AppStrings.noMedicine,
              style: TextStyle(
                color: AppColor.primaryColor4,
                fontSize: 25.sp,
                fontWeight: FontWeight.w700,
                fontFamily: AppStrings.fontFamilyPoppins,
              ),
            ),
          );
        } else {
          return GridView.builder(
            padding: EdgeInsets.only(top: 1.height),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
            ),
            itemCount: medicines.length,
            itemBuilder: (context, index) {
              return MedicineCard(medicine: medicines[index]);
            },
          );
        }
      },
    );
  }
}
