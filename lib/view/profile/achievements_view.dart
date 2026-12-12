import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/controller/water_controller.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/meal_planner/providers/meal_schedule_provider.dart';
import 'package:nutrifix/view/sleep_tracker/providers/sleep_alarm_provider.dart';
import 'package:nutrifix/view/workout_tracker/providers/workout_schedule_provider.dart';

class AchievementsView extends ConsumerStatefulWidget {
  const AchievementsView({super.key});

  @override
  ConsumerState<AchievementsView> createState() => _AchievementsViewState();
}

class _AchievementsViewState extends ConsumerState<AchievementsView> {
  late Future<void> _loading;

  @override
  void initState() {
    super.initState();
    _loading = _loadData();
  }

  Future<void> _loadData() async {
    await Future.wait([
      ref.read(workoutScheduleProvider).load(),
      ref.read(mealScheduleProvider).load(),
      ref.read(sleepAlarmProvider).load(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.appColors.backgroundColor,
      appBar: context.appBar(
        leading: appBarBackButton(
          semanticLabel: l10n.back,
          excludeSemantics: false,
          decorated: false,
          onTap: () => Navigator.pop(context),
        ),
        title: context.appBarTitle(
          l10n.profileAchievementsTitle,
          fontFamily: null,
        ),
      ),
      body: FutureBuilder<void>(
        future: _loading,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.errorMessage),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {
                      setState(() => _loading = _loadData());
                    },
                    child: Text(l10n.commonRetry),
                  ),
                ],
              ),
            );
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
                    color: context.appColors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    l10n.profileAchievementsEmpty,
                    style: TextStyle(
                      color: context.appColors.gray,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              for (final achievement in achievements)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: context.appColors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(color: context.appColors.shadow, blurRadius: 2),
                    ],
                  ),
                  child: ListTile(
                    leading: Icon(
                      achievement.icon,
                      color: achievement.unlocked
                          ? context.appColors.primaryText
                          : context.appColors.gray,
                    ),
                    title: Text(
                      achievement.title,
                      style: TextStyle(
                        color: context.appColors.black,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      achievement.description,
                      style: TextStyle(
                          color: context.appColors.gray, fontSize: 12),
                    ),
                    trailing: Text(
                      achievement.unlocked
                          ? l10n.profileAchievementUnlocked
                          : l10n.profileAchievementLocked,
                      style: TextStyle(
                        color: achievement.unlocked
                            ? context.appColors.primaryText
                            : context.appColors.gray,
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
    final workouts = ref.read(workoutScheduleProvider).byDate(today);
    final meals = ref.read(mealScheduleProvider).byDate(today);
    ref.watch(waterProvider);
    final WaterController water = ref.read(waterProvider.notifier);
    final waterMl = water.totalMl;

    return [
      _Achievement(
        title: l10n.profileAchievementHydration,
        description: l10n.profileAchievementHydrationProgress(
          water.litersValue.toStringAsFixed(1),
          water.goalLitersValue.toStringAsFixed(1),
        ),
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
        unlocked: ref.read(sleepAlarmProvider).alarms.isNotEmpty,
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
