import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/controller/medicine_controller.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

class TopContainer extends ConsumerWidget {
  const TopContainer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int medicineCount = ref.watch(medicineProvider).medicines.length;
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Container(
          alignment: Alignment.topLeft,
          padding: EdgeInsets.only(
              bottom: (MediaQuery.of(context).size.height * 0.01)),
          child: Text(
            AppLocalizations.of(context).worryLess,
            textAlign: TextAlign.start,
            style: TextStyle(
              color: context.appColors.primaryText,
              fontSize: Responsive.of(context).resolveFontSize(18),
              fontWeight: FontWeight.w700,
              fontFamily: AppConstants.fontFamilyPoppins,
            ),
          ),
        ),
        Container(
          alignment: Alignment.topLeft,
          padding: EdgeInsets.only(
              bottom: (MediaQuery.of(context).size.height * 0.01)),
          child: Text(
            AppLocalizations.of(context).welcomeToDailyDose,
            style: TextStyle(
              color: context.appColors.primaryColor4,
              fontSize: Responsive.of(context).resolveFontSize(13),
              fontWeight: FontWeight.w500,
              fontFamily: AppConstants.fontFamilyPoppins,
            ),
          ),
        ),
        SizedBox(height: (MediaQuery.of(context).size.height * 0.02)),
        // Saved medicines count, kept in sync by the provider.
        Container(
          alignment: Alignment.center,
          padding: EdgeInsets.only(
              bottom: (MediaQuery.of(context).size.height * 0.01)),
          child: Text(
            medicineCount.toString(),
            style: TextStyle(
              color: context.appColors.primaryText,
              fontSize: Responsive.of(context).resolveFontSize(18),
              fontWeight: FontWeight.w700,
              fontFamily: AppConstants.fontFamilyPoppins,
            ),
          ),
        ),
      ],
    );
  }
}
