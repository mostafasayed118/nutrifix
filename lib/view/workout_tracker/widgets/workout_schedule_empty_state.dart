import 'package:flutter/material.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/normal_button.dart';

/// Empty state of the workout schedule for the selected day.
class WorkoutScheduleEmptyState extends StatelessWidget {
  const WorkoutScheduleEmptyState({super.key, required this.onAddSchedule});

  final VoidCallback onAddSchedule;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.event_note,
            size: 48,
            color: AppColor.gray.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.workoutScheduleEmpty,
            style: TextStyle(
              color: AppColor.gray,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              fontFamily: AppStrings.fontFamilyPoppins,
            ),
          ),
          const SizedBox(height: 16),
          NormalButton(
            textColor: AppColor.primaryText,
            text: l10n.workoutAddSchedule,
            onPressed: onAddSchedule,
            backgroundColor: AppColor.white,
            widthSize: 180,
            heightSize: 50,
            borderColor: AppColor.primaryText,
            fontSize: 18,
          ),
        ],
      ),
    );
  }
}
