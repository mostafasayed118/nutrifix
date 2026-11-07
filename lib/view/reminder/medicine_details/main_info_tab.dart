import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:fitness_workout_app_1/core/utils/responsive.dart';

class MainInfoTab extends StatelessWidget {
  const MainInfoTab({
    super.key,
    required this.fieldTitle,
    required this.fieldInfo,
  });
  final String fieldTitle;
  final String fieldInfo;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: (MediaQuery.of(context).size.width * 0.4),
      height: (MediaQuery.of(context).size.height * 0.1),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              fieldTitle,
              style: Theme.of(context).textTheme.titleSmall!.copyWith(
                    color: AppColor.gray,
                    fontWeight: FontWeight.w500,
                    fontFamily: AppStrings.fontFamilyHind,
                    fontSize: Responsive.of(context).resolveFontSize(12),
                  ),
            ),
            SizedBox(height: (MediaQuery.of(context).size.height * 0.003)),
            Text(
              fieldInfo,
              style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                    color: AppColor.black,
                    fontWeight: FontWeight.w700,
                    fontFamily: AppStrings.fontFamilyHind,
                    fontSize: Responsive.of(context).resolveFontSize(14),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
