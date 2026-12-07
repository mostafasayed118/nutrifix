import 'package:flutter/material.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/widget/today_target_cell.dart';

class ActivityTargetCard extends StatelessWidget {
  const ActivityTargetCard({
    super.key,
    required this.waterLiters,
    required this.steps,
    required this.onAddTarget,
  });

  final String waterLiters;
  final String steps;
  final VoidCallback onAddTarget;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 25,
        horizontal: 15,
      ),
      decoration: BoxDecoration(
        color: AppColor.primaryColor4.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.todayTarget,
                style: TextStyle(
                  color: AppColor.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  fontFamily: AppStrings.fontFamilyBody,
                ),
              ),
              SizedBox(
                width: 30,
                height: 30,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColor.primarySurface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: MaterialButton(
                    onPressed: onAddTarget,
                    padding: EdgeInsets.zero,
                    height: 30,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    textColor: AppColor.primaryText,
                    minWidth: double.maxFinite,
                    elevation: 0,
                    color: Colors.transparent,
                    child: Icon(
                      Icons.add,
                      color: AppColor.onPrimary,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: TodayTargetCell(
                  icon: AppAssets.glassIcon,
                  value: waterLiters,
                  title: AppStrings.waterIntake,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: TodayTargetCell(
                  icon: AppAssets.footIcon,
                  // Manual steps are the only step source; show a
                  // placeholder instead of an invented number.
                  value: steps,
                  title: AppStrings.footSteps,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
