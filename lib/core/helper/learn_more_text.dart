import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:flutter/material.dart';

Widget buildKeyPointText(String title, String subTitle) {
  return Column(
    children: [
      Text(
        title,
        style: TextStyle(
          color: AppColor.primaryText,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          fontFamily: AppStrings.fontFamilyBody,
        ),
      ),
      const SizedBox(height: 5),
      Text(
        textAlign: TextAlign.center,
        subTitle,
        style: TextStyle(
          color: AppColor.primaryColor4,
          fontSize: 13,
          fontWeight: FontWeight.w500,
          fontFamily: AppStrings.fontFamilyBody,
        ),
      ),
    ],
  );
}
