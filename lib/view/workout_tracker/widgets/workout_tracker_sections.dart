import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_detail_data.dart';
import 'package:nutrifix/widget/generate_plans.dart';
import 'package:nutrifix/widget/normal_button.dart';
import 'package:nutrifix/widget/upcoming_workout_row.dart';
import 'package:nutrifix/widget/what_train_row.dart';

/// Daily workout shortcut to the workout schedule screen.
class WorkoutDailyScheduleCard extends StatelessWidget {
  const WorkoutDailyScheduleCard({
    super.key,
    required this.onCheck,
  });

  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
      decoration: BoxDecoration(
        color: context.appColors.primaryColor4.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              AppLocalizations.of(context).dailyWorkout,
              style: TextStyle(
                color: context.appColors.black,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                fontFamily: AppConstants.fontFamilyBody,
              ),
            ),
          ),
          const SizedBox(width: 8),
          NormalButton(
            textColor: context.appColors.primaryText,
            text: AppLocalizations.of(context).check,
            onPressed: onCheck,
            backgroundColor: context.appColors.white,
            widthSize: 72,
            heightSize: 32,
            borderColor: context.appColors.primaryText,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ],
      ),
    );
  }
}

/// Upcoming workouts, the empty state, and the full scheduled list.
class WorkoutUpcomingSection extends StatelessWidget {
  const WorkoutUpcomingSection({
    super.key,
    required this.l10n,
    required this.contentWidth,
    required this.hasScheduled,
    required this.upcomingRows,
    required this.detailRows,
    required this.onAddSchedule,
    required this.onOpenDetail,
  });

  final AppLocalizations l10n;
  final double contentWidth;
  final bool hasScheduled;
  final List<UpcomingWorkoutData> upcomingRows;
  final List<WorkoutDetailData> detailRows;
  final VoidCallback onAddSchedule;
  final Future<void> Function(WorkoutDetailData wObj) onOpenDetail;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.of(context).upcomingWorkout,
              style: TextStyle(
                color: context.appColors.black,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: AppConstants.fontFamilyPoppins,
              ),
            ),
          ],
        ),
        if (!hasScheduled)
          _buildEmptyState(context)
        else ...[
          if (upcomingRows.isNotEmpty)
            ListView.builder(
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: upcomingRows.length,
              itemBuilder: (context, index) {
                return UpcomingWorkoutRow(
                  wObj: upcomingRows[index],
                );
              },
            ),
          SizedBox(height: contentWidth * 0.05),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context).whatDoYouWant,
                style: TextStyle(
                  color: context.appColors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: AppConstants.fontFamilyPoppins,
                ),
              ),
            ],
          ),
          ListView.builder(
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: detailRows.length,
            itemBuilder: (context, index) {
              final wObj = detailRows[index];
              return InkWell(
                onTap: () async {
                  await onOpenDetail(wObj);
                },
                child: WhatTrainRow(wObj: wObj),
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Column(
      children: [
        Icon(
          Icons.event_note,
          size: 48,
          color: context.appColors.gray.withValues(alpha: 0.5),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.workoutScheduleEmpty,
          style: TextStyle(
            color: context.appColors.gray,
            fontSize: 16,
            fontWeight: FontWeight.w500,
            fontFamily: AppConstants.fontFamilyPoppins,
          ),
        ),
        const SizedBox(height: 16),
        NormalButton(
          textColor: context.appColors.primaryText,
          text: l10n.workoutAddSchedule,
          onPressed: onAddSchedule,
          backgroundColor: context.appColors.white,
          widthSize: 180,
          heightSize: 50,
          borderColor: context.appColors.primaryText,
          fontSize: 18,
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

/// Plan generator block of the workout tracker.
class WorkoutPlanGeneratorSection extends StatelessWidget {
  const WorkoutPlanGeneratorSection({
    super.key,
    required this.l10n,
    required this.onPressed,
  });

  final AppLocalizations l10n;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.workoutPlanGenerator,
              style: TextStyle(
                color: context.appColors.black,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: AppConstants.fontFamilyPoppins,
              ),
            ),
          ],
        ),
        PlanGeneratorWidget(
          titleText: l10n.workoutPlanGenerator,
          subTitleText: l10n.workoutCustomizedPlans,
          onPressed: onPressed,
        ),
      ],
    );
  }
}
