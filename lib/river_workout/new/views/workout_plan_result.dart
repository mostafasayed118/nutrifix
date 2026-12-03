import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_strings.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widget/normal_button.dart';
import '../viewmodels/workout_plan_viewmodel.dart';

class WorkoutPlanResult extends ConsumerWidget {
  const WorkoutPlanResult({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final WorkoutPlanState state = ref.watch(workoutPlanProvider);
    final plan = state.plan;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        centerTitle: true,
        elevation: 0,
        leading: InkWell(
          onTap: () {
            AppRoutes.pop(context);
          },
          child: Container(
            margin: const EdgeInsets.all(8),
            height: 40,
            width: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              // color: TColor.lightGray,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Image.asset(
              AppAssets.leftArrowIcon,
              width: 30,
              height: 30,
              fit: BoxFit.contain,
            ),
          ),
        ),
        title: Text(
          l10n.aiWorkoutResultTitle,
          style: TextStyle(
            color: AppColor.black,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            fontFamily: AppStrings.fontFamilyPoppins,
          ),
        ),
        actions: [
          InkWell(
            onTap: () {
              AppRoutes.navigate(context, AppRoutes.selectView);
            },
            child: Container(
              margin: const EdgeInsets.all(8),
              height: 40,
              width: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                // color: TColor.lightGray,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Image.asset(
                AppAssets.twoDotsIcon,
                width: 30,
                height: 30,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
      backgroundColor: AppColor.backgroundColor,
      body: plan == null
          ? Center(
              child: Text(
                l10n.aiWorkoutNoPlanGenerated,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColor.dangerText,
                  fontFamily: AppStrings.fontFamilyBody,
                ),
              ),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      plan.title,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColor.primaryText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      plan.subtitle,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColor.primaryColor4,
                        fontFamily: AppStrings.fontFamilyBody,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      plan.description,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColor.black,
                        fontFamily: AppStrings.fontFamilyBody,
                      ),
                    ),
                    const SizedBox(height: 20),
                    NormalButton(
                      textColor: AppColor.primaryText,
                      text: l10n.save,
                      onPressed: () => ref
                          .read(workoutPlanProvider.notifier)
                          .saveWorkoutPlan(),
                      backgroundColor: AppColor.white,
                      widthSize: 300,
                      heightSize: 60,
                      borderColor: AppColor.primaryText,
                      fontSize: 22,
                    ),
                    const SizedBox(height: 20),
                    NormalButton(
                      textColor: AppColor.primaryText,
                      text: l10n.aiSavedRequestsButton,
                      onPressed: () {
                        // Navigate to saved requests page
                        AppRoutes.navigate(
                          context,
                          AppRoutes.workoutSavedRequests,
                        );
                      },
                      backgroundColor: AppColor.white,
                      widthSize: 300,
                      heightSize: 60,
                      borderColor: AppColor.primaryText,
                      fontSize: 22,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
