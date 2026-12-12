import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';

Widget buildKeyPointText(BuildContext context, String title, String subTitle) {
  return Column(
    children: [
      Text(
        title,
        style: TextStyle(
          color: context.appColors.primaryText,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          fontFamily: AppConstants.fontFamilyBody,
        ),
      ),
      const SizedBox(height: 5),
      Text(
        textAlign: TextAlign.center,
        subTitle,
        style: TextStyle(
          color: context.appColors.primaryColor4,
          fontSize: 13,
          fontWeight: FontWeight.w500,
          fontFamily: AppConstants.fontFamilyBody,
        ),
      ),
    ],
  );
}
