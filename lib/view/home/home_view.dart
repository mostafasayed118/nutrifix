import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/controller/bmi_controller.dart';
import 'package:nutrifix/core/controller/water_controller.dart';
import 'package:nutrifix/core/settings/manual_health_store.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/home/dashboard_stats.dart';
import 'package:nutrifix/view/home/widgets/water_intake_card.dart';
import 'package:nutrifix/view/home/widgets/workout_progress_card.dart';
import 'package:nutrifix/widget/normal_button.dart';
import 'package:nutrifix/widget/manual_health_entry_dialog.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:simple_circular_progress_bar/simple_circular_progress_bar.dart';

import '../../widget/workout_row.dart';
import '../workout_tracker/workout_schedule_store.dart';
import 'workout_trend.dart';

class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  @override
  HomeViewState createState() => HomeViewState();
}

class HomeViewState extends ConsumerState<HomeView>
    with WidgetsBindingObserver {
  final WaterController waterController = Get.find<WaterController>();
  final ManualHealthStore manualHealthStore = ManualHealthStore();
  final TextEditingController textController = TextEditingController();
  late DashboardStats _stats;

  WorkoutTrend _trend = const WorkoutTrend(
    labels: <String>[],
    values: <int>[],
    bucketStarts: <DateTime>[],
    usesCompletion: false,
  );
  bool _monthly = false;
  int _workoutRevision = -1;
  List<Map<String, dynamic>> _workoutCache = const <Map<String, dynamic>>[];

  /// The "latest workout" list is built from the real workout schedule.
  /// Entries only carry calories and duration when a real value was stored, so
  /// missing metrics are rendered as a placeholder, never an invented number.
  List<Map<String, dynamic>> lastWorkoutArr() {
    if (_workoutRevision == WorkoutScheduleStore.revision) {
      return _workoutCache;
    }
    final entries = WorkoutScheduleStore.entries.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    const images = [
      "assets/images/Workout_1.png",
      "assets/images/Workout_2.png",
      "assets/images/Workout_3.png",
    ];
    final result = entries.take(3).toList().asMap().entries.map((indexed) {
      final entry = indexed.value;
      return <String, dynamic>{
        "name": entry.title,
        "image": images[indexed.key % images.length],
        "kcal": entry.caloriesKcal?.toString() ?? "--",
        "time": entry.durationMinutes?.toString() ?? "--",
        "progress": entry.done ? 1.0 : 0.0,
        "entry": entry,
      };
    }).toList();
    _workoutRevision = WorkoutScheduleStore.revision;
    _workoutCache = result;
    return result;
  }

  /// The BMI the card can honestly show: a value calculated in this session
  /// if one exists, otherwise the value derived from the saved profile.
  double? get _bmiValue {
    final parsed = double.tryParse(ref.read(bmiProvider).bmi);
    if (parsed != null) {
      return parsed;
    }
    return _stats.bmi;
  }

  String _bmiHint(AppLocalizations l10n) {
    final bmi = _bmiValue;
    if (bmi == null) {
      return l10n.homeBmiAddMeasurements;
    }
    if (bmi < 18.5) {
      return l10n.homeBmiUnderweight;
    }
    if (bmi < 25) {
      return l10n.homeNormalWeightHint;
    }
    if (bmi < 30) {
      return l10n.homeBmiOverweight;
    }
    if (bmi < 35) {
      return l10n.homeBmiObese;
    }
    return l10n.homeBmiExtremelyObese;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _stats = DashboardStats.load();
    _rebuildTrend();
    _refreshStats();
  }

  void _rebuildTrend() {
    _trend = buildWorkoutTrend(
      bucketCount: _monthly ? 4 : 7,
      daysPerBucket: _monthly ? 7 : 1,
      labelBuilder: _monthly ? _weekLabel : _weekdayLabel,
    );
  }

  String _weekdayLabel(DateTime day) {
    switch (day.weekday) {
      case DateTime.monday:
        return AppStrings.monday;
      case DateTime.tuesday:
        return AppStrings.tuesday;
      case DateTime.wednesday:
        return AppStrings.wednesday;
      case DateTime.thursday:
        return AppStrings.thursday;
      case DateTime.friday:
        return AppStrings.friday;
      case DateTime.saturday:
        return AppStrings.saturday;
      default:
        return AppStrings.sunday;
    }
  }

  String _weekLabel(DateTime start) => '${start.day}/${start.month}';

  void _onRangeChanged(bool monthly) {
    setState(() {
      _monthly = monthly;
      _rebuildTrend();
    });
  }

  Future<void> _refreshStats() async {
    final stats = await DashboardStats.loadAsync();
    if (!mounted) {
      return;
    }
    setState(() {
      _stats = stats;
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
    final lastWorkoutArr = this.lastWorkoutArr();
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${AppStrings.welcomeBack},",
                              style: TextStyle(
                                color: AppColor.gray,
                                fontSize: 12,
                                fontFamily: AppStrings.fontFamilyBody,
                              ),
                            ),
                            Text(
                              stats.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColor.black,
                                fontSize: 25,
                                fontWeight: FontWeight.w700,
                                fontFamily: AppStrings.fontFamilyBody,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          AppRoutes.navigate(context, AppRoutes.notifications);
                        },
                        icon: Image.asset(
                          AppAssets.notificationActiveIcon,
                          width: 25,
                          height: 25,
                          fit: BoxFit.fitHeight,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: contentWidth * 0.05),
                  Container(
                    height: bmiCardHeight,
                    decoration: BoxDecoration(
                      color: AppColor.primaryColor4,
                      borderRadius: BorderRadius.circular(contentWidth * 0.075),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Image.asset(
                          AppAssets.homeImageBackgroundDots,
                          height: bmiCardHeight,
                          width: double.maxFinite,
                          fit: BoxFit.cover,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 25,
                            vertical: 25,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppStrings.bmi,
                                      style: TextStyle(
                                        color: AppColor.onPrimary,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: AppStrings.fontFamilyBody,
                                      ),
                                    ),
                                    Text(
                                      _bmiHint(l10n),
                                      style: TextStyle(
                                        color: AppColor.onPrimary
                                            .withValues(alpha: 0.7),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: AppStrings.fontFamilyBody,
                                      ),
                                    ),
                                    SizedBox(height: contentWidth * 0.05),
                                    NormalButton(
                                      textColor: AppColor.primaryText,
                                      text: AppStrings.viewMore,
                                      onPressed: () {
                                        AppRoutes.navigate(
                                          context,
                                          AppRoutes.homePageBmi,
                                        );
                                        //Function to go to BMI
                                      },
                                      backgroundColor: AppColor.white,
                                      widthSize: 120,
                                      heightSize: 30,
                                      borderColor: AppColor.primaryText,
                                      fontSize: 14,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              SizedBox(
                                width: bmiRingSize,
                                height: bmiRingSize,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    PieChart(
                                      PieChartData(
                                        pieTouchData: PieTouchData(
                                          touchCallback: (
                                            FlTouchEvent event,
                                            pieTouchResponse,
                                          ) {},
                                        ),
                                        startDegreeOffset: 250,
                                        borderData: FlBorderData(show: false),
                                        sectionsSpace: 1,
                                        centerSpaceRadius: 0,
                                        sections: showingSections(),
                                      ),
                                    ),
                                    FractionallySizedBox(
                                      widthFactor: 0.56,
                                      heightFactor: 0.56,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: AppColor.white,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              _bmiValue?.toStringAsFixed(1) ??
                                                  '--',
                                              style: TextStyle(
                                                color: AppColor.primaryText,
                                                fontFamily:
                                                    AppStrings.fontFamilyBody,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: contentWidth * 0.05),
                  Container(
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
                  ),
                  SizedBox(height: contentWidth * 0.05),
                  Text(
                    AppStrings.activityStatus,
                    style: TextStyle(
                      color: AppColor.black,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      fontFamily: AppStrings.fontFamilyBody,
                    ),
                  ),
                  SizedBox(height: contentWidth * 0.02),
                  InkWell(
                    key: const Key('manualStepsCard'),
                    onTap: () => openManualHealthEntry(context, isSteps: true),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        height: (contentWidth * 0.4).clamp(200.0, 320.0),
                        width: double.maxFinite,
                        decoration: BoxDecoration(
                          color: AppColor.primaryColor4.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Stack(
                          alignment: Alignment.topLeft,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 20,
                                horizontal: 20,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.steps,
                                    style: TextStyle(
                                      color: AppColor.black,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: AppStrings.fontFamilyBody,
                                    ),
                                  ),
                                  Text(
                                    stepsValue?.toString() ?? '--',
                                    style: TextStyle(
                                      color: AppColor.primaryText,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: AppStrings.fontFamilyPoppins,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Center(
                              child: Icon(
                                Icons.directions_walk,
                                size: 46,
                                color: AppColor.gray.withValues(alpha: 0.35),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: contentWidth * 0.02),
                  InkWell(
                    key: const Key('manualHeartRateCard'),
                    onTap: () => openManualHealthEntry(context, isSteps: false),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        height: (contentWidth * 0.4).clamp(200.0, 320.0),
                        width: double.maxFinite,
                        decoration: BoxDecoration(
                          color: AppColor.primaryColor4.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Stack(
                          alignment: Alignment.topLeft,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 20,
                                horizontal: 20,
                              ),
                              // Keep the copy clear of the centred heart icon when
                              // the system text scale is enlarged.
                              child: FractionallySizedBox(
                                widthFactor: 0.68,
                                alignment: AlignmentDirectional.topStart,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppStrings.heartRate,
                                      style: TextStyle(
                                        color: AppColor.black,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        fontFamily: AppStrings.fontFamilyBody,
                                      ),
                                    ),
                                    Text(
                                      heartRateValue == null
                                          ? '-- BPM'
                                          : '$heartRateValue BPM',
                                      style: TextStyle(
                                        color: AppColor.primaryText,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        fontFamily:
                                            AppStrings.fontFamilyPoppins,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Center(
                              child: Icon(
                                Icons.monitor_heart_outlined,
                                size: 46,
                                color: AppColor.gray.withValues(alpha: 0.35),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: contentWidth * 0.07),
                  Row(
                    children: [
                      Expanded(
                        child: WaterIntakeCard(
                          waterController: waterController,
                          textController: textController,
                          width: contentWidth,
                        ),
                      ),
                      SizedBox(width: contentWidth * 0.05),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 20,
                                horizontal: 20,
                              ),
                              width: double.maxFinite,
                              height: (contentWidth * 0.47).clamp(200.0, 320.0),
                              decoration: BoxDecoration(
                                color: AppColor.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                      color: AppColor.shadow, blurRadius: 2),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.homeNextAlarm,
                                    style: TextStyle(
                                      color: AppColor.black,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: AppStrings.fontFamilyPoppins,
                                    ),
                                  ),
                                  Text(
                                    stats.nextAlarmLabel,
                                    style: TextStyle(
                                      color: AppColor.primaryText,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: AppStrings.fontFamilyBody,
                                    ),
                                  ),
                                  // The illustration yields to the copy at large
                                  // text scales instead of pushing past the card.
                                  const SizedBox(height: 8),
                                  Flexible(
                                    child: Image.asset(
                                      AppAssets.homeImageTSleepGraph,
                                      width: double.maxFinite,
                                      fit: BoxFit.fitWidth,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: contentWidth * 0.05),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 25,
                                horizontal: 20,
                              ),
                              width: double.maxFinite,
                              height: (contentWidth * 0.45).clamp(200.0, 320.0),
                              decoration: BoxDecoration(
                                color: AppColor.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                      color: AppColor.shadow, blurRadius: 2),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppStrings.calories,
                                    style: TextStyle(
                                      color: AppColor.black,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: AppStrings.fontFamilyPoppins,
                                    ),
                                  ),
                                  Text(
                                    '${stats.caloriesConsumed} kCal',
                                    style: TextStyle(
                                      color: AppColor.primaryText,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: AppStrings.fontFamilyBody,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    alignment: Alignment.center,
                                    child: SizedBox(
                                      width: (contentWidth * 0.2)
                                          .clamp(40.0, 90.0),
                                      height: (contentWidth * 0.2)
                                          .clamp(40.0, 90.0),
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Container(
                                            width: (contentWidth * 0.15)
                                                .clamp(30.0, 70.0),
                                            height: (contentWidth * 0.15)
                                                .clamp(30.0, 70.0),
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: AppColor.primaryG1,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(
                                                contentWidth * 0.075,
                                              ),
                                            ),
                                            child: FittedBox(
                                              child: Text(
                                                '${stats.caloriesRemaining}kCal\nLeft',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  color: AppColor.onPrimary,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w500,
                                                  fontFamily:
                                                      AppStrings.fontFamilyBody,
                                                ),
                                              ),
                                            ),
                                          ),
                                          SimpleCircularProgressBar(
                                            progressStrokeWidth: 10,
                                            backStrokeWidth: 10,
                                            startAngle: -180,
                                            progressColors: AppColor.primaryG1,
                                            valueNotifier: ValueNotifier(
                                              stats.caloriesGoal <= 0
                                                  ? 0.0
                                                  : (stats.caloriesConsumed /
                                                          stats.caloriesGoal)
                                                      .clamp(0.0, 1.0)
                                                      .toDouble(),
                                            ),
                                            backColor: AppColor.lightGray,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: contentWidth * 0.1),
                  WorkoutProgressCard(
                    monthly: _monthly,
                    trend: _trend,
                    onRangeChanged: _onRangeChanged,
                    width: contentWidth,
                  ),
                  SizedBox(height: contentWidth * 0.05),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppStrings.latestWorkout,
                        style: TextStyle(
                          color: AppColor.black,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          fontFamily: AppStrings.fontFamilyPoppins,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: contentWidth * 0.05),
                  ListView.builder(
                    padding: EdgeInsets.zero,
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: lastWorkoutArr.length,
                    itemBuilder: (context, index) {
                      var wObj = lastWorkoutArr[index] as Map? ?? {};
                      return InkWell(
                        onTap: () {
                          AppRoutes.navigate(
                            context,
                            AppRoutes.finishedWorkout,
                            arguments: wObj["entry"],
                          );
                        },
                        child: WorkoutRow(wObj: wObj),
                      );
                    },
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

  List<PieChartSectionData> showingSections() {
    // The filled arc follows the real BMI (0 when no BMI is known yet).
    final bmi = _bmiValue;
    final filled = bmi == null ? 0.0 : (bmi / 40).clamp(0.0, 1.0).toDouble();
    return List.generate(2, (i) {
      var color0 = AppColor.primaryColor1;

      switch (i) {
        case 0:
          return PieChartSectionData(
            color: color0,
            value: filled * 100,
            title: '',
            radius: 50,
            titlePositionPercentageOffset: 0.55,
          );
        case 1:
          return PieChartSectionData(
            color: AppColor.lightGray,
            value: (1 - filled) * 100,
            title: '',
            radius: 42,
            titlePositionPercentageOffset: 0.55,
          );
        default:
          throw Error();
      }
    });
  }
}
