import 'package:fitness_workout_app_1/core/models/medicine_type.dart';
import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/view/reminder/new_entry/new_entry_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';
import 'package:fitness_workout_app_1/core/utils/responsive.dart';

class MedicineTypeColumn extends StatelessWidget {
  const MedicineTypeColumn({
    super.key,
    required this.medicineType,
    required this.name,
    required this.iconPath,
    required this.isSelected,
  });
  final MedicineType medicineType;
  final String name;
  final String iconPath;
  final bool isSelected;
  @override
  Widget build(BuildContext context) {
    final NewEntryController newEntryController =
        Get.find<NewEntryController>();
    return GestureDetector(
      onTap: () {
        //select medicine type
        // create a new block for selecting and adding new entry
        newEntryController.updateSelectedMedicine(medicineType);
      },
      child: Column(
        children: [
          Container(
            width: 20.width,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2.height),
              color: isSelected ? AppColor.primarySurface : AppColor.white,
              boxShadow: [
                BoxShadow(
                  color: isSelected
                      ? AppColor.primaryColor1
                      : AppColor.primaryColor4,
                  blurRadius: 2,
                ),
              ],
            ),
            child: Center(
              child: Padding(
                padding: EdgeInsets.only(top: 1.height, bottom: 1.height),
                child: SvgPicture.asset(
                  iconPath,
                  height: 7.height,
                  colorFilter: ColorFilter.mode(
                    isSelected ? AppColor.onPrimary : AppColor.primaryText,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: 1.height),
            child: Container(
              width: 20.width,
              height: 4.height,
              decoration: BoxDecoration(
                color:
                    isSelected ? AppColor.primarySurface : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  name,
                  style: Theme.of(context).textTheme.titleSmall!.copyWith(
                        color: isSelected
                            ? AppColor.onPrimary
                            : AppColor.primaryText,
                        fontFamily: AppStrings.fontFamilyHind,
                        fontWeight: FontWeight.w600,
                        fontSize: 12.sp,
                      ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
