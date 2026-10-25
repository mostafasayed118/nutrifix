import 'dart:math' as math;

import 'package:dotted_dashed_line/dotted_dashed_line.dart';
import 'package:fitness_workout_app_1/core/controller/bmi_controller.dart';
import 'package:fitness_workout_app_1/core/controller/water_controller.dart';
import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/bmi/home_page_bmi.dart';
import 'package:fitness_workout_app_1/view/home/activity_tracker_view.dart';
import 'package:fitness_workout_app_1/view/home/dashboard_stats.dart';
import 'package:fitness_workout_app_1/view/home/finished_workout_view.dart';
import 'package:fitness_workout_app_1/view/water_tracker/water_tracker_view.dart';
import 'package:fitness_workout_app_1/widget/normal_button.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:simple_animation_progress_bar/simple_animation_progress_bar.dart';
import 'package:simple_circular_progress_bar/simple_circular_progress_bar.dart';

import '../../widget/workout_row.dart';
import '../workout_tracker/workout_schedule_store.dart';
import 'notification_view.dart';
import 'workout_trend.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  HomeViewState createState() => HomeViewState();
}

class HomeViewState extends State<HomeView> with WidgetsBindingObserver {
  final WaterController waterController = Get.isRegistered<WaterController>()
      ? Get.find<WaterController>()
      : Get.put(WaterController());
  final TextEditingController textController = TextEditingController();
  late DashboardStats _stats;

  List<int> showingTooltipOnSpots = [];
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
  /// A schedule entry stores no calorie/duration information, so those
  /// metrics are rendered as a placeholder instead of an invented number.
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
        "kcal": "--",
        "time": "--",
        "progress": entry.done ? 1.0 : 0.0,
      };
    }).toList();
    _workoutRevision = WorkoutScheduleStore.revision;
    _workoutCache = result;
    return result;
  }

  /// The BMI the card can honestly show: a value calculated in this session
  /// if one exists, otherwise the value derived from the saved profile.
  double? get _bmiValue {
    if (Get.isRegistered<BMIController>()) {
      final parsed = double.tryParse(Get.find<BMIController>().bmi.value);
      if (parsed != null) {
        return parsed;
      }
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

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    final l10n = AppLocalizations.of(context);
    final stats = _stats;
    final lastWorkoutArr = this.lastWorkoutArr();
    final trendSpots = <FlSpot>[
      for (var i = 0; i < _trend.values.length; i++)
        FlSpot(i.toDouble(), _trend.values[i].toDouble()),
    ];
    final trendMaxY = math.max(4.0, _trend.maxValue * 1.25);
    final progressBarsData = [
      LineChartBarData(
        spots: trendSpots,
        isCurved: true,
        barWidth: 4,
        isStrokeCapRound: true,
        dotData: const FlDotData(show: false),
        belowBarData: BarAreaData(
          show: true,
          gradient: LinearGradient(
            colors: [
              AppColor.primaryColor1.withValues(alpha: 0.4),
              AppColor.primaryColor2.withValues(alpha: 0.1),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        color: AppColor.primaryColor4.withValues(alpha: 0.4),
      ),
    ];

    final tooltipsOnBar = progressBarsData[0];

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${AppStrings.welcomeBack},",
                          style: TextStyle(
                            color: AppColor.gray,
                            fontSize: 12,
                            fontFamily: AppStrings.fontFamilyHind,
                          ),
                        ),
                        Text(
                          stats.displayName,
                          style: TextStyle(
                            color: AppColor.black,
                            fontSize: 25,
                            fontWeight: FontWeight.w700,
                            fontFamily: AppStrings.fontFamilyHind,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const NotificationView(),
                          ),
                        );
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
                SizedBox(height: media.width * 0.05),
                Container(
                  height: media.width * 0.4,
                  decoration: BoxDecoration(
                    color: AppColor.primaryColor4,
                    borderRadius: BorderRadius.circular(media.width * 0.075),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Image.asset(
                        AppAssets.homeImageBackgroundDots,
                        height: media.width * 0.4,
                        width: double.maxFinite,
                        fit: BoxFit.fitHeight,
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
                                      fontFamily: AppStrings.fontFamilyHind,
                                    ),
                                  ),
                                  Text(
                                    _bmiHint(l10n),
                                    style: TextStyle(
                                      color: AppColor.onPrimary
                                          .withValues(alpha: 0.7),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: AppStrings.fontFamilyHind,
                                    ),
                                  ),
                                  SizedBox(height: media.width * 0.05),
                                  SizedBox(
                                    width: 120,
                                    height: 35,
                                    child: NormalButton(
                                      textColor: AppColor.primaryText,
                                      text: AppStrings.viewMore,
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                const HomePageBmi(),
                                          ),
                                        );
                                        //Function to go to BMI
                                      },
                                      backgroundColor: AppColor.white,
                                      widthSize: 120,
                                      heightSize: 30,
                                      borderColor: AppColor.primaryText,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            AspectRatio(
                              aspectRatio: 1,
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
                                  Text(
                                    _bmiValue?.toStringAsFixed(1) ?? '--',
                                    style: TextStyle(
                                      color: AppColor.primaryText,
                                      fontFamily: AppStrings.fontFamilyHind,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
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
                SizedBox(height: media.width * 0.05),
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 15,
                    horizontal: 15,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.primaryColor4.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppStrings.todayTarget,
                        style: TextStyle(
                          color: AppColor.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppStrings.fontFamilyHind,
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        height: 30,
                        child: NormalButton(
                          textColor: AppColor.primaryText,
                          text: AppStrings.check,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const ActivityTrackerView(),
                              ),
                            );
                          },
                          backgroundColor: AppColor.white,
                          widthSize: 80,
                          heightSize: 30,
                          borderColor: AppColor.primaryText,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: media.width * 0.05),
                Text(
                  AppStrings.activityStatus,
                  style: TextStyle(
                    color: AppColor.black,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    fontFamily: AppStrings.fontFamilyHind,
                  ),
                ),
                SizedBox(height: media.width * 0.02),
                ClipRRect(
                  borderRadius: BorderRadius.circular(25),
                  child: Container(
                    height: media.width * 0.4,
                    width: double.maxFinite,
                    decoration: BoxDecoration(
                      color: AppColor.primaryColor4.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(25),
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
                                AppStrings.heartRate,
                                style: TextStyle(
                                  color: AppColor.black,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: AppStrings.fontFamilyHind,
                                ),
                              ),
                              Text(
                                // No heart-rate source is wired up yet, so the
                                // metric shows a placeholder instead of a
                                // fabricated value.
                                "-- BPM",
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
                            Icons.monitor_heart_outlined,
                            size: 46,
                            color: AppColor.gray.withValues(alpha: 0.35),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: media.width * 0.07),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: media.width * 1.01,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 15,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.white,
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(color: AppColor.shadow, blurRadius: 2),
                          ],
                        ),
                        child: Row(
                          children: [
                            SimpleAnimationProgressBar(
                              height: media.width * 0.84,
                              width: media.width * 0.07,
                              backgroundColor: AppColor.lightGray,
                              foregroundColor: AppColor.primaryColor1,
                              ratio: 0.5,
                              direction: Axis.vertical,
                              curve: Curves.fastLinearToSlowEaseIn,
                              duration: const Duration(seconds: 5),
                              borderRadius: BorderRadius.circular(15),
                              gradientColor: LinearGradient(
                                colors: AppColor.primaryG4,
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                              ),
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GestureDetector(
                                    onTap: () => Get.to(
                                      () => const WaterTrackerView(),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          AppStrings.waterIntake,
                                          style: TextStyle(
                                            color: AppColor.black,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            fontFamily:
                                                AppStrings.fontFamilyHind,
                                          ),
                                        ),
                                        Obx(
                                          () => Text(
                                            waterController.litersText,
                                            style: TextStyle(
                                              color: AppColor.primaryText,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              fontFamily:
                                                  AppStrings.fontFamilyPoppins,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    AppStrings.realTimeUpdates,
                                    style: TextStyle(
                                      color: AppColor.gray,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: AppStrings.fontFamilyPoppins,
                                    ),
                                  ),
                                  Obx(() {
                                    final waterTimeline = <Map<String, String>>[
                                      {
                                        'title': l10n.water,
                                        'subtitle':
                                            '${waterController.totalMl} ml',
                                      },
                                      {
                                        'title': AppStrings.todayTarget,
                                        'subtitle':
                                            '${WaterController.dailyGoalMl} ml',
                                      },
                                    ];
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children:
                                          waterTimeline.map((waterObject) {
                                        final isLast =
                                            waterObject == waterTimeline.last;
                                        return Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Container(
                                                  margin: const EdgeInsets
                                                      .symmetric(
                                                    vertical: 4,
                                                  ),
                                                  width: 10,
                                                  height: 7,
                                                  decoration: BoxDecoration(
                                                    color: AppColor
                                                        .primaryColor1
                                                        .withValues(alpha: 0.5),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      5,
                                                    ),
                                                  ),
                                                ),
                                                if (!isLast)
                                                  DottedDashedLine(
                                                    height: media.width * 0.078,
                                                    width: 0,
                                                    axis: Axis.vertical,
                                                    dashColor: AppColor
                                                        .primaryColor1
                                                        .withValues(
                                                      alpha: 0.5,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            const SizedBox(width: 10),
                                            Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  waterObject['title']
                                                      .toString(),
                                                  style: TextStyle(
                                                    color: AppColor.gray,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w600,
                                                    fontFamily: AppStrings
                                                        .fontFamilyHind,
                                                  ),
                                                ),
                                                Text(
                                                  waterObject['subtitle']
                                                      .toString(),
                                                  style: TextStyle(
                                                    color: AppColor.primaryText,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                    fontFamily: AppStrings
                                                        .fontFamilyHind,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        );
                                      }).toList(),
                                    );
                                  }),
                                  SizedBox(height: media.width * 0.001),
                                  TextField(
                                    controller: textController,
                                    cursorColor: AppColor.primaryBorder,
                                    decoration: InputDecoration(
                                      hintText: AppStrings.addMlHint,
                                      hintStyle: TextStyle(
                                        color: AppColor.primaryText,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: AppStrings.fontFamilyHind,
                                      ),
                                      suffixIcon: IconButton(
                                        icon: Image.asset(
                                          AppAssets.homeAddWaterIcon,
                                        ),
                                        color: AppColor.primaryText,
                                        padding: const EdgeInsets.all(0),
                                        onPressed: () {
                                          final parsed = int.tryParse(
                                            textController.text.trim(),
                                          );
                                          final ml =
                                              parsed == null || parsed <= 0
                                                  ? WaterController.glassMl
                                                  : parsed;
                                          waterController.addMilliliters(ml);
                                          textController.clear();
                                          Get.snackbar(
                                            AppStrings.waterIntake,
                                            waterController.litersText,
                                            duration:
                                                const Duration(seconds: 2),
                                          );
                                        },
                                        tooltip: AppStrings.addWaterIntake,
                                      ),
                                      border: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      errorBorder: InputBorder.none,
                                      disabledBorder: InputBorder.none,
                                    ),
                                    style: TextStyle(
                                      color: AppColor.primaryText,
                                      fontSize: 10.3,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: AppStrings.fontFamilyHind,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: media.width * 0.05),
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
                            height: media.width * 0.47,
                            decoration: BoxDecoration(
                              color: AppColor.white,
                              borderRadius: BorderRadius.circular(25),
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
                                    fontFamily: AppStrings.fontFamilyHind,
                                  ),
                                ),
                                const Spacer(),
                                Image.asset(
                                  AppAssets.homeImageTSleepGraph,
                                  width: double.maxFinite,
                                  fit: BoxFit.fitWidth,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: media.width * 0.05),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 25,
                              horizontal: 20,
                            ),
                            width: double.maxFinite,
                            height: media.width * 0.45,
                            decoration: BoxDecoration(
                              color: AppColor.white,
                              borderRadius: BorderRadius.circular(25),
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
                                    fontFamily: AppStrings.fontFamilyHind,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  alignment: Alignment.center,
                                  child: SizedBox(
                                    width: media.width * 0.2,
                                    height: media.width * 0.2,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Container(
                                          width: media.width * 0.15,
                                          height: media.width * 0.15,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: AppColor.primaryG1,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              media.width * 0.075,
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
                                                    AppStrings.fontFamilyHind,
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
                SizedBox(height: media.width * 0.1),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppStrings.workoutProgress,
                      style: TextStyle(
                        color: AppColor.black,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        fontFamily: AppStrings.fontFamilyPoppins,
                      ),
                    ),
                    Container(
                      height: 30,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: AppColor.white.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: AppColor.primaryColor1,
                          width: 2,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton(
                          value:
                              _monthly ? AppStrings.monthly : AppStrings.weekly,
                          items: [AppStrings.weekly, AppStrings.monthly]
                              .map(
                                (name) => DropdownMenuItem(
                                  value: name,
                                  child: Text(
                                    name,
                                    style: TextStyle(
                                      color: AppColor.primaryColor4,
                                      fontSize: 14,
                                      fontFamily: AppStrings.fontFamilyHind,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _monthly = value == AppStrings.monthly;
                              showingTooltipOnSpots.clear();
                              _rebuildTrend();
                            });
                          },
                          icon: Icon(
                            Icons.expand_more,
                            color: AppColor.primaryText,
                          ),
                          hint: Text(
                            AppStrings.weekly,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColor.primaryText,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              fontFamily: AppStrings.fontFamilyHind,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: media.width * 0.05),
                Container(
                  padding: const EdgeInsets.only(left: 15),
                  height: media.width * 0.5,
                  width: double.maxFinite,
                  child: LineChart(
                    LineChartData(
                      showingTooltipIndicators: showingTooltipOnSpots.map((
                        index,
                      ) {
                        if (index >= tooltipsOnBar.spots.length) {
                          return const ShowingTooltipIndicators([]);
                        }
                        return ShowingTooltipIndicators([
                          LineBarSpot(
                            tooltipsOnBar,
                            progressBarsData.indexOf(tooltipsOnBar),
                            tooltipsOnBar.spots[index],
                          ),
                        ]);
                      }).toList(),
                      lineTouchData: LineTouchData(
                        enabled: true,
                        handleBuiltInTouches: false,
                        touchCallback:
                            (FlTouchEvent event, LineTouchResponse? response) {
                          if (response == null ||
                              response.lineBarSpots == null) {
                            return;
                          }
                          if (event is FlTapUpEvent) {
                            final spotIndex =
                                response.lineBarSpots!.first.spotIndex;
                            showingTooltipOnSpots.clear();
                            setState(() {
                              showingTooltipOnSpots.add(spotIndex);
                            });
                          }
                        },
                        mouseCursorResolver:
                            (FlTouchEvent event, LineTouchResponse? response) {
                          if (response == null ||
                              response.lineBarSpots == null) {
                            return SystemMouseCursors.basic;
                          }
                          return SystemMouseCursors.click;
                        },
                        getTouchedSpotIndicator:
                            (LineChartBarData barData, List<int> spotIndexes) {
                          return spotIndexes.map((index) {
                            return TouchedSpotIndicatorData(
                              const FlLine(color: Colors.transparent),
                              FlDotData(
                                show: true,
                                getDotPainter:
                                    (spot, percent, barData, index) =>
                                        FlDotCirclePainter(
                                  radius: 3,
                                  color: AppColor.onPrimary,
                                  strokeWidth: 3,
                                  strokeColor: AppColor.primaryColor1,
                                ),
                              ),
                            );
                          }).toList();
                        },
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipColor: (_) => AppColor.primaryColor1,
                          tooltipRoundedRadius: 20,
                          getTooltipItems: (List<LineBarSpot> lineBarsSpot) {
                            return lineBarsSpot.map((lineBarSpot) {
                              return LineTooltipItem(
                                l10n.homeMinsAgo(lineBarSpot.x.toInt()),
                                TextStyle(
                                  color: AppColor.onPrimary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              );
                            }).toList();
                          },
                        ),
                      ),
                      lineBarsData: progressBarsData,
                      minY: 0,
                      maxY: trendMaxY,
                      titlesData: FlTitlesData(
                        show: true,
                        leftTitles: const AxisTitles(),
                        topTitles: const AxisTitles(),
                        bottomTitles: AxisTitles(sideTitles: bottomTitles),
                        rightTitles: AxisTitles(sideTitles: rightTitles),
                      ),
                      gridData: FlGridData(
                        show: true,
                        drawHorizontalLine: true,
                        horizontalInterval: 25,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: AppColor.gray.withValues(alpha: 0.15),
                            strokeWidth: 2,
                          );
                        },
                      ),
                      borderData: FlBorderData(
                        show: true,
                        border: Border.all(color: Colors.transparent),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: media.width * 0.05),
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
                SizedBox(height: media.width * 0.05),
                ListView.builder(
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: lastWorkoutArr.length,
                  itemBuilder: (context, index) {
                    var wObj = lastWorkoutArr[index] as Map? ?? {};
                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const FinishedWorkoutView(),
                          ),
                        );
                      },
                      child: WorkoutRow(wObj: wObj),
                    );
                  },
                ),
                SizedBox(height: media.width * 0.1),
              ],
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

  SideTitles get rightTitles => SideTitles(
        getTitlesWidget: rightTitleWidgets,
        showTitles: true,
        interval: 20,
        reservedSize: 40,
      );
  Widget rightTitleWidgets(double value, TitleMeta meta) {
    String text;
    switch (value.toInt()) {
      case 0:
        text = '0%';
        break;
      case 20:
        text = '20%';
        break;
      case 40:
        text = '40%';
        break;
      case 60:
        text = '60%';
        break;
      case 80:
        text = '80%';
        break;
      case 100:
        text = '100%';
        break;
      default:
        return Container();
    }

    return Text(
      text,
      style: TextStyle(color: AppColor.gray, fontSize: 12),
      textAlign: TextAlign.center,
    );
  }

  SideTitles get bottomTitles => SideTitles(
        showTitles: true,
        reservedSize: 32,
        interval: 1,
        getTitlesWidget: bottomTitleWidgets,
      );

  Widget bottomTitleWidgets(double value, TitleMeta meta) {
    var style = TextStyle(
      color: AppColor.gray,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      fontFamily: AppStrings.fontFamilyHind,
    );
    final index = value.toInt();
    final labels = _trend.labels;
    final text = index >= 0 && index < labels.length
        ? Text(labels[index], style: style)
        : const Text('');

    return SideTitleWidget(axisSide: meta.axisSide, space: 10, child: text);
  }
}
