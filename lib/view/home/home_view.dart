import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/controller/bmi_controller.dart';
import 'package:nutrifix/core/settings/locale_controller.dart';
import 'package:nutrifix/core/settings/manual_health_store.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/home/dashboard_stats.dart';
import 'package:nutrifix/view/home/latest_workout_rows.dart';
import 'package:nutrifix/view/home/widgets/activity_status_section.dart';
import 'package:nutrifix/view/home/widgets/bmi_hero_card.dart';
import 'package:nutrifix/view/home/widgets/home_header.dart';
import 'package:nutrifix/view/home/widgets/latest_workout_section.dart';
import 'package:nutrifix/view/home/widgets/today_target_bar.dart';
import 'package:nutrifix/view/home/widgets/water_and_side_cards.dart';
import 'package:nutrifix/view/home/widgets/workout_progress_card.dart';
import 'package:nutrifix/view/home/workout_trend.dart';
import 'package:nutrifix/view/meal_planner/providers/meal_schedule_provider.dart';
import 'package:nutrifix/view/sleep_tracker/providers/sleep_alarm_provider.dart';
import 'package:nutrifix/view/workout_tracker/providers/workout_schedule_provider.dart';
import 'package:nutrifix/widget/manual_health_entry_dialog.dart';

class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});
  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView>
    with WidgetsBindingObserver {
  final ManualHealthStore manualHealthStore = ManualHealthStore();
  final TextEditingController textController = TextEditingController();
  late DashboardStats _stats;

  /// Hoisted out of build: SimpleCircularProgressBar caches the notifier in
  /// its State, so allocating one per build orphaned a fresh notifier (and
  /// froze the ring) on every Home rebuild.
  final ValueNotifier<double> _caloriesProgress = ValueNotifier<double>(0);

  late final LatestWorkoutRows _latestWorkoutRows;

  WorkoutTrend _trend = const WorkoutTrend(
    labels: <String>[],
    values: <int>[],
    bucketStarts: <DateTime>[],
    usesCompletion: false,
  );
  bool _monthly = false;

  /// The BMI the card can honestly show: a value calculated in this session
  /// if one exists, otherwise the value derived from the saved profile.
  double? get _bmiValue => DashboardStats.resolvedBmi(
        sessionBmi: ref.read(bmiProvider).bmi,
        profileBmi: _stats.bmi,
      );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _latestWorkoutRows = LatestWorkoutRows(ref.read(workoutScheduleProvider));
    _stats = DashboardStats.load(
      meals: ref.read(mealScheduleProvider),
      workouts: ref.read(workoutScheduleProvider),
      alarms: ref.read(sleepAlarmProvider),
      l10n: ref.read(appLocalizationsProvider),
    );
    _rebuildTrend();
    _refreshStats();
  }

  void _rebuildTrend() {
    _trend = buildWorkoutTrend(
      bucketCount: _monthly ? 4 : 7,
      daysPerBucket: _monthly ? 7 : 1,
      labelBuilder: _monthly ? _weekLabel : _weekdayLabel,
      schedule: ref.read(workoutScheduleProvider),
    );
  }

  String _weekdayLabel(DateTime day) {
    final l10n = ref.read(appLocalizationsProvider);
    switch (day.weekday) {
      case DateTime.monday:
        return l10n.monday;
      case DateTime.tuesday:
        return l10n.tuesday;
      case DateTime.wednesday:
        return l10n.wednesday;
      case DateTime.thursday:
        return l10n.thursday;
      case DateTime.friday:
        return l10n.friday;
      case DateTime.saturday:
        return l10n.saturday;
      default:
        return l10n.sunday;
    }
  }

  String _weekLabel(DateTime start) => '${start.day}/${start.month}';

  void _onRangeChanged(bool monthly) {
    setState(() {
      _monthly = monthly;
      _rebuildTrend();
    });
  }

  double _caloriesFraction(DashboardStats stats) {
    if (stats.caloriesGoal <= 0) {
      return 0;
    }
    return (stats.caloriesConsumed / stats.caloriesGoal)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  Future<void> _refreshStats() async {
    final stats = await DashboardStats.loadAsync(
      meals: ref.read(mealScheduleProvider),
      workouts: ref.read(workoutScheduleProvider),
      alarms: ref.read(sleepAlarmProvider),
      l10n: ref.read(appLocalizationsProvider),
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _stats = stats;
      _caloriesProgress.value = _caloriesFraction(stats);
      _rebuildTrend();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshStats();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    textController.dispose();
    _caloriesProgress.dispose();
    super.dispose();
  }

  Future<void> openManualHealthEntry(
    BuildContext context, {
    required bool isSteps,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => ManualHealthEntryDialog(
        isSteps: isSteps,
        store: manualHealthStore,
        today: DateTime.now(),
      ),
    );
    if (saved == true && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    final today = DateTime.now();
    final stepsValue = manualHealthStore.stepsFor(today);
    final heartRateValue = manualHealthStore.heartRateFor(today);
    final contentWidth = Responsive.of(context).contentMaxWidth.isFinite &&
            media.width > Responsive.of(context).contentMaxWidth
        ? Responsive.of(context).contentMaxWidth
        : media.width;
    final l10n = AppLocalizations.of(context);
    final stats = _stats;
    final lastWorkoutArr = _latestWorkoutRows.build();
    // The BMI hero grows with the accessibility text scale instead of clipping
    // its copy; the ring keeps its designed size so the card stays balanced.
    final double bmiCardBase = (contentWidth * 0.4).clamp(200.0, 320.0);
    final double bmiTextScale = MediaQuery.textScalerOf(context).scale(1.0);
    final double bmiCardHeight =
        bmiCardBase + (bmiTextScale - 1).clamp(0.0, 1.0) * 170;
    final double bmiRingSize = bmiCardBase - 50;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SingleChildScrollView(
        child: SafeArea(
          child: CenteredContent(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HomeHeader(displayName: stats.displayName),
                  SizedBox(height: contentWidth * 0.05),
                  BmiHeroCard(
                    l10n: l10n,
                    contentWidth: contentWidth,
                    height: bmiCardHeight,
                    ringSize: bmiRingSize,
                    bmiValue: _bmiValue,
                  ),
                  SizedBox(height: contentWidth * 0.05),
                  const TodayTargetBar(),
                  SizedBox(height: contentWidth * 0.05),
                  ActivityStatusSection(
                    l10n: l10n,
                    stepsValue: stepsValue,
                    heartRateValue: heartRateValue,
                    contentWidth: contentWidth,
                    onStepsTap: () =>
                        openManualHealthEntry(context, isSteps: true),
                    onHeartRateTap: () =>
                        openManualHealthEntry(context, isSteps: false),
                  ),
                  SizedBox(height: contentWidth * 0.07),
                  WaterAndSideCards(
                    l10n: l10n,
                    stats: stats,
                    contentWidth: contentWidth,
                    textController: textController,
                    caloriesProgress: _caloriesProgress,
                  ),
                  SizedBox(height: contentWidth * 0.1),
                  WorkoutProgressCard(
                    monthly: _monthly,
                    trend: _trend,
                    onRangeChanged: _onRangeChanged,
                    width: contentWidth,
                  ),
                  SizedBox(height: contentWidth * 0.05),
                  LatestWorkoutSection(
                    items: lastWorkoutArr,
                    contentWidth: contentWidth,
                  ),
                  SizedBox(height: contentWidth * 0.1),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
