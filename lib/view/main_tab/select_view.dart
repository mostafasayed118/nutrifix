import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/river_calories/new/views/home_view.dart';
import 'package:fitness_workout_app_1/view/home/home_view.dart';
import 'package:fitness_workout_app_1/view/photo_progress/photo_progress_view.dart';
import 'package:fitness_workout_app_1/view/reminder/home_page_reminder.dart';
import 'package:fitness_workout_app_1/core/utils/responsive.dart';
import 'package:flutter/material.dart';

import '../../core/utils/app_colors.dart';
import '../meal_planner/meal_planner_view.dart';
import '../sleep_tracker/sleep_tracker_view.dart';
import '../workout_tracker/workout_tracker_view.dart';

class SelectView extends StatelessWidget {
  const SelectView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final responsive = Responsive.of(context);
    final columns = responsive.isCompact ? 1 : (responsive.isMedium ? 2 : 3);

    final features = <_Feature>[
      _Feature(
        icon: Icons.space_dashboard,
        title: l10n.home,
        description: l10n.selectViewHomeDesc,
        page: (_) => const HomeView(),
      ),
      _Feature(
        icon: Icons.fitness_center,
        title: l10n.workoutTracker,
        description: l10n.selectViewWorkoutDesc,
        page: (_) => const WorkoutTrackerView(),
      ),
      _Feature(
        icon: Icons.restaurant_menu,
        title: l10n.mealPlanner,
        description: l10n.selectViewMealDesc,
        page: (_) => const MealPlannerView(),
      ),
      _Feature(
        icon: Icons.bedtime,
        title: l10n.sleepTracker,
        description: l10n.selectViewSleepDesc,
        page: (_) => const SleepTrackerView(),
      ),
      _Feature(
        icon: Icons.insights,
        title: l10n.progressTracker,
        description: l10n.selectViewProgressDesc,
        page: (_) => const PhotoProgressView(),
      ),
      _Feature(
        icon: Icons.local_fire_department,
        title: l10n.caloriesEstimation,
        description: l10n.selectViewCaloriesDesc,
        page: (_) => HomeViewNew(),
      ),
      _Feature(
        icon: Icons.notifications_active,
        title: l10n.reminder,
        description: l10n.selectViewReminderDesc,
        page: (_) => const HomePageReminder(),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        centerTitle: true,
        elevation: 0,
        leading: InkWell(
          onTap: () {
            Navigator.pop(context);
          },
          child: Container(
            margin: const EdgeInsets.all(8),
            height: 40,
            width: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
            child: Image.asset(
              AppAssets.leftArrowIcon,
              width: 30,
              height: 30,
              fit: BoxFit.contain,
            ),
          ),
        ),
        title: Text(
          l10n.selectViewExploreTitle,
          style: TextStyle(
            color: AppColor.black,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            fontFamily: AppStrings.fontFamilyPoppins,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: CenteredContent(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: features.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: responsive.isCompact ? 150 : 156,
              ),
              itemBuilder: (context, index) {
                final feature = features[index];
                return _FeatureCard(
                  feature: feature,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: feature.page),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Feature {
  const _Feature({
    required this.icon,
    required this.title,
    required this.description,
    required this.page,
  });

  final IconData icon;
  final String title;
  final String description;
  final WidgetBuilder page;
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.feature, required this.onTap});

  final _Feature feature;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColor.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColor.divider),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColor.backgroundColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    feature.icon,
                    color: AppColor.primaryText,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        feature.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColor.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppStrings.fontFamilyPoppins,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        feature.description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColor.gray,
                          fontSize: 12,
                          fontFamily: AppStrings.fontFamilyHind,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: AppColor.primaryText,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
