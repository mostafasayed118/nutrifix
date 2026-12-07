import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrifix/core/controller/medicine_controller.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/core/utils/responsive.dart';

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
          padding: EdgeInsets.only(
              bottom: (MediaQuery.of(context).size.height * 0.01)),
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
        // Saved medicines count, kept in sync by the provider.
        Container(
          alignment: Alignment.center,
          padding: EdgeInsets.only(
              bottom: (MediaQuery.of(context).size.height * 0.01)),
          child: Text(
            medicineCount.toString(),
            style: TextStyle(
              color: AppColor.primaryText,
              fontSize: Responsive.of(context).resolveFontSize(18),
              fontWeight: FontWeight.w700,
              fontFamily: AppStrings.fontFamilyPoppins,
            ),
          ),
        ),
      ],
    );
  }
}
