import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/core/utils/responsive.dart';
import 'package:flutter/material.dart';

import '../core/utils/app_colors.dart';

class SettingRow extends StatelessWidget {
  final String icon;
  final String title;
  final VoidCallback onPressed;

  const SettingRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSmallScreen = Responsive.of(context).isCompact;

    return Semantics(
      button: true,
      label: title,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            height: isSmallScreen ? 48 : 50,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  icon,
                  height: isSmallScreen ? 15 : 30,
                  width: isSmallScreen ? 15 : 30,
                  fit: BoxFit.contain,
                ),
                SizedBox(width: isSmallScreen ? 15 : 20),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColor.black,
                      fontSize: isSmallScreen ? 12 : 16,
                      fontFamily: AppStrings.fontFamilyHind,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Image.asset(
                  AppAssets.rightArrowNormalIcon,
                  height: isSmallScreen ? 18 : 36,
                  width: isSmallScreen ? 18 : 36,
                  fit: BoxFit.contain,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
