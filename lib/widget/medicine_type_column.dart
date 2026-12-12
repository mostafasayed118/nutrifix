import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/models/medicine_type.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/view/reminder/new_entry/new_entry_controller.dart';

class MedicineTypeColumn extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        //select medicine type
        // create a new block for selecting and adding new entry
        ref
            .read(newEntryProvider.notifier)
            .updateSelectedMedicine(medicineType);
      },
      child: Column(
        children: [
          Container(
            width: (MediaQuery.of(context).size.width * 0.2),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(
                  (MediaQuery.of(context).size.height * 0.02)),
              color: isSelected
                  ? context.appColors.primarySurface
                  : context.appColors.white,
              boxShadow: [
                BoxShadow(
                  color: isSelected
                      ? context.appColors.primaryColor1
                      : context.appColors.primaryColor4,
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
                    isSelected
                        ? context.appColors.onPrimary
                        : context.appColors.primaryText,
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
                color: isSelected
                    ? context.appColors.primarySurface
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  name,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: isSelected
                            ? context.appColors.onPrimary
                            : context.appColors.primaryText,
                        fontFamily: AppConstants.fontFamilyBody,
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
