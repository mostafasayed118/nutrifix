// ignore_for_file: deprecated_member_use

import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/models/medicine.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/reminder/medicine_details/medicine_details.dart';
import 'package:nutrifix/widget/medicine_icon.dart';

class MedicineCard extends StatelessWidget {
  const MedicineCard({super.key, required this.medicine});
  final Medicine medicine;
  //for getting the current details of the saved items

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final String medicineName = medicine.getName;
    return InkWell(
      highlightColor: context.appColors.white,
      splashColor: context.appColors.primaryColor1.withValues(alpha: 0.2),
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
          color: context.appColors.white,
          borderRadius: BorderRadius.circular(
              (MediaQuery.of(context).size.height * 0.02)),
          boxShadow: [
            BoxShadow(blurRadius: 2, color: context.appColors.primaryColor1)
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            MedicineIcon(medicine: medicine),
            const Spacer(),
            //hero tag animation, later
            Hero(
              tag: medicineName,
              child: Text(
                medicineName,
                overflow: TextOverflow.fade,
                textAlign: TextAlign.start,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFamily: AppConstants.fontFamilyPoppins,
                      color: context.appColors.black,
                      fontSize: Responsive.of(context).resolveFontSize(15),
                    ),
              ),
            ),
            SizedBox(height: (MediaQuery.of(context).size.height * 0.003)),
            //time interval data with condition, later
            Text(
              l10n.reminderEveryNHour(medicine.interval.toString()),
              overflow: TextOverflow.fade,
              textAlign: TextAlign.start,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                    fontFamily: AppConstants.fontFamilyPoppins,
                    color: context.appColors.black.withValues(alpha: 0.7),
                    fontSize: Responsive.of(context).resolveFontSize(10),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
