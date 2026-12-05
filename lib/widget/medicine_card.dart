// ignore_for_file: deprecated_member_use

import 'package:nutrifix/core/models/medicine.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/reminder/medicine_details/medicine_details.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:nutrifix/core/utils/responsive.dart';

class MedicineCard extends StatelessWidget {
  const MedicineCard({super.key, required this.medicine});
  final Medicine medicine;
  //for getting the current details of the saved items

  Hero makeIcon(BuildContext context, double size) {
    // Stored types are the enum names (Bottle/Pill/Syringe/Tablet) written by
    // the entry form, independent of locale. Compare against those names,
    // never the localized labels, or Arabic cards fall through to the error icon.

    if (medicine.medicineType == 'Bottle') {
      return Hero(
        tag: medicine.medicineName! + medicine.medicineType!,
        child: SvgPicture.asset(
          AppAssets.bottleIcon,
          color: AppColor.primaryText,
          height: (MediaQuery.of(context).size.height * 0.07),
        ),
      );
    } else if (medicine.medicineType == 'Pill') {
      return Hero(
        tag: medicine.medicineName! + medicine.medicineType!,
        child: SvgPicture.asset(
          AppAssets.pillIcon,
          color: AppColor.primaryColor4,
          height: (MediaQuery.of(context).size.height * 0.07),
        ),
      );
    } else if (medicine.medicineType == 'Syringe') {
      return Hero(
        tag: medicine.medicineName! + medicine.medicineType!,
        child: SvgPicture.asset(
          AppAssets.syringeIcon,
          color: AppColor.primaryText,
          height: (MediaQuery.of(context).size.height * 0.07),
        ),
      );
    } else if (medicine.medicineType == 'Tablet') {
      return Hero(
        tag: medicine.medicineName! + medicine.medicineType!,
        child: SvgPicture.asset(
          AppAssets.tabletIcon,
          color: AppColor.primaryColor4,
          height: (MediaQuery.of(context).size.height * 0.07),
        ),
      );
    }
    //in case of no medicine type icon selection
    return Hero(
      tag: medicine.medicineName! + medicine.medicineType!,
      child: Icon(Icons.error, color: AppColor.red, size: size),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return InkWell(
      highlightColor: AppColor.white,
      splashColor: AppColor.primaryColor1.withValues(alpha: 0.2),
      onTap: () {
        //go to details activity with animation, later

        Navigator.of(context).push(
          PageRouteBuilder<void>(
            pageBuilder: (
              BuildContext context,
              Animation<double> animation,
              Animation<double> secondaryAnimation,
            ) {
              return AnimatedBuilder(
                animation: animation,
                builder: (context, Widget? child) {
                  return Opacity(
                    opacity: animation.value,
                    child: MedicineDetails(medicine),
                  );
                },
              );
            },
            transitionDuration: const Duration(milliseconds: 500),
          ),
        );
      },
      child: Container(
        padding: EdgeInsets.only(
          left: (MediaQuery.of(context).size.width * 0.02),
          right: (MediaQuery.of(context).size.width * 0.02),
          top: (MediaQuery.of(context).size.height * 0.01),
          bottom: (MediaQuery.of(context).size.height * 0.02),
        ),
        margin: EdgeInsets.all((MediaQuery.of(context).size.height * 0.01)),
        decoration: BoxDecoration(
          color: AppColor.white,
          borderRadius: BorderRadius.circular(
              (MediaQuery.of(context).size.height * 0.02)),
          boxShadow: [BoxShadow(blurRadius: 2, color: AppColor.primaryColor1)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            //call the function here icon type
            //later we will the icon issue
            makeIcon(context, (MediaQuery.of(context).size.height * 0.07)),
            const Spacer(),
            //hero tag animation, later
            Hero(
              tag: medicine.medicineName!,
              child: Text(
                medicine.medicineName!,
                overflow: TextOverflow.fade,
                textAlign: TextAlign.start,
                style: Theme.of(context).textTheme.titleLarge!.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFamily: AppStrings.fontFamilyPoppins,
                      color: AppColor.black,
                      fontSize: Responsive.of(context).resolveFontSize(15),
                    ),
              ),
            ),
            SizedBox(height: (MediaQuery.of(context).size.height * 0.003)),
            //time interval data with condition, later
            Text(
              medicine.interval == 1
                  ? l10n.reminderEveryNHour(medicine.interval.toString())
                  : l10n.reminderEveryNHour(medicine.interval.toString()),
              overflow: TextOverflow.fade,
              textAlign: TextAlign.start,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    fontWeight: FontWeight.w500,
                    fontFamily: AppStrings.fontFamilyPoppins,
                    color: AppColor.black.withValues(alpha: 0.7),
                    fontSize: Responsive.of(context).resolveFontSize(10),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
