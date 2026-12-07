import 'package:flutter/material.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/widget/normal_button.dart';

class TodayTargetBar extends StatelessWidget {
  const TodayTargetBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 15,
        horizontal: 15,
      ),
      decoration: BoxDecoration(
        color: AppColor.primaryColor4.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              AppStrings.todayTarget,
              style: TextStyle(
                color: AppColor.black,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                fontFamily: AppStrings.fontFamilyBody,
              ),
            ),
          ),
          const SizedBox(width: 8),
          NormalButton(
            textColor: AppColor.primaryText,
            text: AppStrings.check,
            onPressed: () {
              AppRoutes.navigate(
                context,
                AppRoutes.activityTracker,
              );
            },
            backgroundColor: AppColor.white,
            widthSize: 80,
            heightSize: 30,
            borderColor: AppColor.primaryText,
            fontSize: 14,
          ),
        ],
      ),
    );
  }
}
