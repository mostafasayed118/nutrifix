import 'package:nutrifix/core/controller/water_controller.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_store.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_alarm_store.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_store.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AchievementsView extends StatefulWidget {
  const AchievementsView({super.key});

  @override
  State<AchievementsView> createState() => _AchievementsViewState();
}

class _AchievementsViewState extends State<AchievementsView> {
  late final Future<void> _loading = _loadData();

  Future<void> _loadData() async {
    await Future.wait([
      WorkoutScheduleStore.load(),
      MealScheduleStore.load(),
      SleepAlarmStore.load(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        centerTitle: true,
        elevation: 0,
        leading: Semantics(
          button: true,
          label: l10n.back,
          child: InkWell(
            onTap: () => Navigator.pop(context),
            child: Container(
              margin: const EdgeInsets.all(8),
              height: 40,
              width: 40,
              alignment: Alignment.center,
              child: Image.asset(
                AppAssets.leftArrowIcon,
                width: 30,
                height: 30,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        title: Text(
          l10n.profileAchievementsTitle,
          style: TextStyle(
            color: AppColor.black,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: FutureBuilder<void>(
        future: _loading,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final achievements = _buildAchievements(l10n);
          final unlockedCount =
              achievements.where((item) => item.unlocked).length;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (unlockedCount == 0)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColor.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    l10n.profileAchievementsEmpty,
                    style: TextStyle(
                      color: AppColor.gray,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              for (final achievement in achievements)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: AppColor.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(color: AppColor.shadow, blurRadius: 2),
                    ],
                  ),
                  child: ListTile(
                    leading: Icon(
                      achievement.icon,
                      color: achievement.unlocked
                          ? AppColor.primaryText
                          : AppColor.gray,
                    ),
                    title: Text(
                      achievement.title,
                      style: TextStyle(
                        color: AppColor.black,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      achievement.description,
                      style: TextStyle(color: AppColor.gray, fontSize: 12),
                    ),
                    trailing: Text(
                      achievement.unlocked
                          ? l10n.profileAchievementUnlocked
                          : l10n.profileAchievementLocked,
                      style: TextStyle(
                        color: achievement.unlocked
                            ? AppColor.primaryText
                            : AppColor.gray,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  List<_Achievement> _buildAchievements(AppLocalizations l10n) {
    final today = DateTime.now();
    final workouts = WorkoutScheduleStore.byDate(today);
    final meals = MealScheduleStore.byDate(today);
    final water = Get.isRegistered<WaterController>()
        ? Get.find<WaterController>()
        : null;
    final waterMl = water?.totalMl ?? 0;

    return [
      _Achievement(
        title: l10n.profileAchievementHydration,
        description: water == null
            ? l10n.profileAchievementHydrationDesc
            : l10n.profileAchievementHydrationProgress(water.litersText),
        icon: Icons.water_drop,
        unlocked: waterMl >= WaterController.dailyGoalMl,
      ),
      _Achievement(
        title: l10n.profileAchievementFirstWorkout,
        description: l10n.profileAchievementFirstWorkoutDesc,
        icon: Icons.fitness_center,
        unlocked: workouts.isNotEmpty,
      ),
      _Achievement(
        title: l10n.profileAchievementWorkoutFinisher,
        description: l10n.profileAchievementWorkoutFinisherDesc,
        icon: Icons.check_circle,
        unlocked: workouts.any((entry) => entry.done),
      ),
      _Achievement(
        title: l10n.profileAchievementMealLogger,
        description: l10n.profileAchievementMealLoggerDesc,
        icon: Icons.restaurant,
        unlocked: meals.isNotEmpty,
      ),
      _Achievement(
        title: l10n.profileAchievementSleepPlanner,
        description: l10n.profileAchievementSleepPlannerDesc,
        icon: Icons.bedtime,
        unlocked: SleepAlarmStore.alarms.isNotEmpty,
      ),
    ];
  }
}

class _Achievement {
  const _Achievement({
    required this.title,
    required this.description,
    required this.icon,
    required this.unlocked,
  });

  final String title;
  final String description;
  final IconData icon;
  final bool unlocked;
}
