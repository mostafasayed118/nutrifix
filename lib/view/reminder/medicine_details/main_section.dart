// ignore_for_file: deprecated_member_use

import 'package:fitness_workout_app_1/core/models/medicine.dart';
import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/reminder/medicine_details/main_info_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../../core/utils/app_assets.dart';

class MainSection extends StatelessWidget {
  const MainSection({super.key, this.medicine});
  final Medicine? medicine;
  Hero makeIcon(BuildContext context, double size) {
    if (medicine!.medicineType == 'Bottle') {
      return Hero(
        tag: medicine!.medicineName! + medicine!.medicineType!,
        child: SvgPicture.asset(
          AppAssets.bottleIcon,
          color: AppColor.primaryText,
          height: (MediaQuery.of(context).size.height * 0.07),
        ),
      );
    } else if (medicine!.medicineType == 'Pill') {
      return Hero(
        tag: medicine!.medicineName! + medicine!.medicineType!,
        child: SvgPicture.asset(
          AppAssets.pillIcon,
          color: AppColor.primaryColor4,
          height: (MediaQuery.of(context).size.height * 0.07),
        ),
      );
    } else if (medicine!.medicineType == 'Syringe') {
      return Hero(
        tag: medicine!.medicineName! + medicine!.medicineType!,
        child: SvgPicture.asset(
          AppAssets.syringeIcon,
          color: AppColor.primaryText,
          height: (MediaQuery.of(context).size.height * 0.07),
        ),
      );
    } else if (medicine!.medicineType == 'Tablet') {
      return Hero(
        tag: medicine!.medicineName! + medicine!.medicineType!,
        child: SvgPicture.asset(
          AppAssets.tabletIcon,
          color: AppColor.primaryColor4,
          height: (MediaQuery.of(context).size.height * 0.07),
        ),
      );
    }
    //in case of no medicine type icon selection
    return Hero(
      tag: medicine!.medicineName! + medicine!.medicineType!,
      child: Icon(Icons.error, color: AppColor.red, size: size),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        makeIcon(context, (MediaQuery.of(context).size.height * 0.07)),
        SizedBox(width: (MediaQuery.of(context).size.width * 0.02)),
        Column(
          children: [
            Hero(
              tag: medicine!.medicineName!,
              child: Material(
                color: Colors.transparent,
                child: MainInfoTab(
                  fieldTitle: l10n.reminderMedicineNameTitle,
                  fieldInfo: medicine!.medicineName!,
                ),
              ),
            ),
            MainInfoTab(
              fieldTitle: l10n.reminderDosageFieldTitle,
              fieldInfo: medicine!.dosage == 0
                  ? l10n.reminderNotSpecified
                  : "${medicine!.dosage} mg",
            ),
          ],
        ),
      ],
    );
  }
}
