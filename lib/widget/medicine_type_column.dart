import 'package:nutrifix/core/models/medicine_type.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/view/reminder/new_entry/new_entry_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:nutrifix/core/utils/responsive.dart';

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
            width: (MediaQuery.of(context).size.width * 0.2),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(
                  (MediaQuery.of(context).size.height * 0.02)),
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
                padding: EdgeInsets.only(
                    top: (MediaQuery.of(context).size.height * 0.01),
                    bottom: (MediaQuery.of(context).size.height * 0.01)),
                child: SvgPicture.asset(
                  iconPath,
                  height: (MediaQuery.of(context).size.height * 0.07),
                  colorFilter: ColorFilter.mode(
                    isSelected ? AppColor.onPrimary : AppColor.primaryText,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
                top: (MediaQuery.of(context).size.height * 0.01)),
            child: Container(
              width: (MediaQuery.of(context).size.width * 0.2),
              height: (MediaQuery.of(context).size.height * 0.04),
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
                        fontSize: Responsive.of(context).resolveFontSize(12),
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
