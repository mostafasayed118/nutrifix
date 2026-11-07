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
            height: isSmallScreen ? 50 : 48,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  icon,
                  height: isSmallScreen ? 30 : 15,
                  width: isSmallScreen ? 30 : 15,
                  fit: BoxFit.contain,
                ),
                SizedBox(width: isSmallScreen ? 20 : 15),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColor.black,
                      fontSize: isSmallScreen ? 16 : 12,
                      fontFamily: AppStrings.fontFamilyHind,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Image.asset(
                  AppAssets.rightArrowNormalIcon,
                  height: isSmallScreen ? 36 : 18,
                  width: isSmallScreen ? 36 : 18,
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
