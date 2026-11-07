import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:fitness_workout_app_1/core/utils/responsive.dart';

class PanelTitle extends StatelessWidget {
  const PanelTitle({super.key, required this.title, required this.isRequired});
  final String title;
  final bool isRequired;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: (MediaQuery.of(context).size.height * 0.02)),
      child: Text.rich(
        TextSpan(
          children: <TextSpan>[
            TextSpan(
              text: title,
              style: Theme.of(context).textTheme.labelMedium!.copyWith(
                    color: AppColor.black,
                    fontFamily: AppStrings.fontFamilyHind,
                    fontWeight: FontWeight.w700,
                    fontSize: Responsive.of(context).resolveFontSize(13),
                  ),
            ),
            TextSpan(
              text: isRequired ? " *" : "",
              style: Theme.of(context).textTheme.labelMedium!.copyWith(
                    color: AppColor.red,
                    fontFamily: AppStrings.fontFamilyHind,
                    fontWeight: FontWeight.w700,
                    fontSize: Responsive.of(context).resolveFontSize(13),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
