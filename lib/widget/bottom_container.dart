import 'package:nutrifix/core/controller/medicine_controller.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/widget/medicine_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nutrifix/core/utils/responsive.dart';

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
                fontSize: Responsive.of(context).resolveFontSize(25),
                fontWeight: FontWeight.w700,
                fontFamily: AppStrings.fontFamilyPoppins,
              ),
            ),
          );
        } else {
          return GridView.builder(
            padding: EdgeInsets.only(
                top: (MediaQuery.of(context).size.height * 0.01)),
            // Square cells fit the designed card; at large text scales the card
            // needs more height, so the ratio shrinks with the text scale.
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.0 -
                  (MediaQuery.textScalerOf(context).scale(1.0) - 1)
                          .clamp(0.0, 1.0) *
                      0.28,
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
