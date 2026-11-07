import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/core/utils/responsive.dart';
import 'package:flutter/material.dart';

import '../core/utils/app_colors.dart';

class TodayTargetCell extends StatelessWidget {
  final String icon;
  final String value;
  final String title;
  const TodayTargetCell({
    super.key,
    required this.icon,
    required this.value,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSmallScreen = Responsive.of(context).isCompact;

    return Container(
      height: isSmallScreen ? 70 : 120,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Image.asset(
            icon,
            width: isSmallScreen ? 40 : 80,
            height: isSmallScreen ? 40 : 80,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: AppColor.primaryColor4,
                    fontWeight: FontWeight.w600,
                    fontSize: isSmallScreen ? 16 : 20,
                    fontFamily: AppStrings.fontFamilyHind,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: TextStyle(
                    color: AppColor.black,
                    fontSize: isSmallScreen ? 12 : 16,
                    fontWeight: FontWeight.w500,
                    fontFamily: AppStrings.fontFamilyHind,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
