import 'dart:math' as math;

import 'package:fitness_workout_app_1/core/controller/water_controller.dart';
import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:fitness_workout_app_1/core/utils/app_logger.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_colors.dart';
import '../../widget/latest_activity_row.dart';
import '../../widget/today_target_cell.dart';
import '../main_tab/main_tab_view.dart';
import '../main_tab/select_view.dart';
import '../workout_tracker/models/workout_schedule_entry.dart';
import '../workout_tracker/workout_schedule_store.dart';
import 'daily_target_store.dart';
import 'workout_trend.dart';

enum _ChartRange { weekly, monthly }

class ActivityTrackerView extends StatefulWidget {
  const ActivityTrackerView({super.key});

  @override
  State<ActivityTrackerView> createState() => _ActivityTrackerViewState();
}

class _ActivityTrackerViewState extends State<ActivityTrackerView> {
  int touchedIndex = -1;

  _ChartRange _range = _ChartRange.weekly;
  int _target = DailyTargetStore.defaultTarget;
  WorkoutTrend _trend = const WorkoutTrend(
    labels: <String>[],
    values: <int>[],
    bucketStarts: <DateTime>[],
    usesCompletion: false,
  );

  final WaterController waterController = Get.isRegistered<WaterController>()
      ? Get.find<WaterController>()
      : Get.put(WaterController());
  final TextEditingController _targetController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _target = DailyTargetStore.targetFor(DateTime.now());
    _rebuildTrend();
    _load();
  }

  @override
  void dispose() {
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      await WorkoutScheduleStore.load();
      await DailyTargetStore.load();
    } catch (error) {
      AppLogger.error('_ActivityTrackerViewState._load', error);
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _target = DailyTargetStore.targetFor(DateTime.now());
      _rebuildTrend();
    });
  }

  void _rebuildTrend() {
    final weekly = _range == _ChartRange.weekly;
    _trend = buildWorkoutTrend(
      bucketCount: weekly ? 7 : 4,
      daysPerBucket: weekly ? 1 : 7,
      labelBuilder: weekly ? _weekdayLabel : _weekLabel,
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

  String _weekdayCompleteLabel(DateTime day) {
    switch (day.weekday) {
      case DateTime.monday:
        return AppStrings.mondayComplete;
      case DateTime.tuesday:
        return AppStrings.tuesdayComplete;
      case DateTime.wednesday:
        return AppStrings.wednesdayComplete;
      case DateTime.thursday:
        return AppStrings.thursdayComplete;
      case DateTime.friday:
        return AppStrings.fridayComplete;
      case DateTime.saturday:
        return AppStrings.saturdayComplete;
      default:
        return AppStrings.sundayComplete;
    }
  }

  String _weekLabel(DateTime start) => '${start.day}/${start.month}';

  List<String> get _tooltipTitles {
    final weekly = _range == _ChartRange.weekly;
    return _trend.bucketStarts
        .map(
          (start) => weekly ? _weekdayCompleteLabel(start) : _weekLabel(start),
        )
        .toList();
  }

  /// The daily target expressed in the unit of the current range.
  int get _rangeTarget => _range == _ChartRange.weekly ? _target : _target * 7;

  double get _chartMaxY {
    final target = _rangeTarget.toDouble();
    final dataMax = _trend.maxValue.toDouble();
    return math.max(math.max(target * 1.5, dataMax * 1.25), 4);
  }

  List<Map<String, String>> _latestActivities(AppLocalizations l10n) {
    final now = DateTime.now();
    final completed = WorkoutScheduleStore.entries.where((e) => e.done).toList()
      ..sort((a, b) => _momentOf(b).compareTo(_momentOf(a)));
    return completed.take(3).map((entry) {
      final minutes = math.max(0, now.difference(_momentOf(entry)).inMinutes);
      return <String, String>{
        "image": "assets/images/latest_workout_1.png",
        "title": entry.title,
        "time": l10n.homeMinsAgo(minutes),
      };
    }).toList();
  }

  DateTime _momentOf(WorkoutScheduleEntry entry) => DateTime(
        entry.date.year,
        entry.date.month,
        entry.date.day,
        entry.hour,
        entry.minute,
      );

  Future<void> _openTargetDialog() async {
    _targetController.text = '$_target';
    final saved = await showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColor.white,
          title: Text(
            AppStrings.todayTarget,
            style: TextStyle(
              color: AppColor.black,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              fontFamily: AppStrings.fontFamilyHind,
            ),
          ),
          content: TextField(
            controller: _targetController,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: '$_target',
              hintStyle: TextStyle(
                color: AppColor.gray,
                fontFamily: AppStrings.fontFamilyHind,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppStrings.cancel),
            ),
            TextButton(
              onPressed: () {
                final parsed = int.tryParse(_targetController.text.trim());
                Navigator.pop(context, parsed);
              },
              child: Text(AppStrings.ok),
            ),
          ],
        );
      },
    );
    if (saved == null || !mounted) {
      return;
    }
    DailyTargetStore.setTarget(DateTime.now(), saved);
    setState(() {
      _target = saved;
    });
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    final l10n = AppLocalizations.of(context);
    final latestArr = _latestActivities(l10n);
    final maxY = _chartMaxY;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        centerTitle: true,
        elevation: 0,
        leading: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return const MainTabView();
                },
              ),
            );
          },
          child: Container(
            margin: const EdgeInsets.all(10),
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
          AppStrings.activityTracker,
          style: TextStyle(
            color: AppColor.black,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            fontFamily: AppStrings.fontFamilyHind,
          ),
        ),
        actions: [
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SelectView()),
              );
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
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 35, horizontal: 25),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 25,
                  horizontal: 15,
                ),
                decoration: BoxDecoration(
                  color: AppColor.primaryColor4.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(15),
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
                            fontFamily: AppStrings.fontFamilyHind,
                          ),
                        ),
                        SizedBox(
                          width: 30,
                          height: 30,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColor.primarySurface,
                              // gradient: LinearGradient(
                              //   colors: TColor.primaryG1,
                              // ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: MaterialButton(
                              onPressed: _openTargetDialog,
                              padding: EdgeInsets.zero,
                              height: 30,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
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
                          child: Obx(
                            () => TodayTargetCell(
                              icon: AppAssets.glassIcon,
                              value:
                                  '${(waterController.totalMl / 1000).toStringAsFixed(1)}L',
                              title: AppStrings.waterIntake,
                            ),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: TodayTargetCell(
                            icon: AppAssets.footIcon,
                            // No step counter is wired up yet: show a
                            // placeholder instead of an invented number.
                            value: '--',
                            title: AppStrings.footSteps,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: media.width * 0.1),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.activityProgress,
                        style: TextStyle(
                          color: AppColor.black,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppStrings.fontFamilyPoppins,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${AppStrings.todayTarget}: $_target',
                        style: TextStyle(
                          color: AppColor.gray,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          fontFamily: AppStrings.fontFamilyHind,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    height: 30,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: AppColor.white,
                      // gradient: LinearGradient(colors: TColor.primaryG1),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: AppColor.primaryBorder),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton(
                        items: [AppStrings.weekly, AppStrings.monthly]
                            .map(
                              (name) => DropdownMenuItem(
                                value: name,
                                child: Text(
                                  name,
                                  style: TextStyle(
                                    color: AppColor.gray,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: AppStrings.fontFamilyHind,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            _range = value == AppStrings.monthly
                                ? _ChartRange.monthly
                                : _ChartRange.weekly;
                            touchedIndex = -1;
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
                height: media.width * 0.5,
                padding: const EdgeInsets.symmetric(
                  vertical: 15,
                  horizontal: 0,
                ),
                decoration: BoxDecoration(
                  color: AppColor.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(color: AppColor.shadow, blurRadius: 3),
                  ],
                ),
                child: BarChart(
                  BarChartData(
                    minY: 0,
                    maxY: maxY,
                    extraLinesData: ExtraLinesData(
                      horizontalLines: [
                        if (_rangeTarget > 0)
                          HorizontalLine(
                            y: _rangeTarget.toDouble(),
                            color:
                                AppColor.primaryColor1.withValues(alpha: 0.5),
                            strokeWidth: 1.5,
                            dashArray: [6, 4],
                          ),
                      ],
                    ),
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipColor: (_) => Colors.grey,
                        tooltipHorizontalAlignment: FLHorizontalAlignment.right,
                        tooltipMargin: 10,
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          final index = group.x;
                          final titles = _tooltipTitles;
                          final title =
                              index < titles.length ? titles[index] : '';
                          final values = _trend.values;
                          final value =
                              index < values.length ? values[index] : 0;
                          return BarTooltipItem(
                            '$title\n',
                            TextStyle(
                              color: AppColor.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            children: <TextSpan>[
                              TextSpan(
                                text: value.toString(),
                                style: TextStyle(
                                  color: AppColor.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      touchCallback: (FlTouchEvent event, barTouchResponse) {
                        setState(() {
                          if (!event.isInterestedForInteractions ||
                              barTouchResponse == null ||
                              barTouchResponse.spot == null) {
                            touchedIndex = -1;
                            return;
                          }
                          touchedIndex =
                              barTouchResponse.spot!.touchedBarGroupIndex;
                        });
                      },
                    ),
                    titlesData: FlTitlesData(
                      show: true,
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: getTitles,
                          reservedSize: 38,
                        ),
                      ),
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    barGroups: showingGroups(maxY),
                    gridData: const FlGridData(show: false),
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
                      fontWeight: FontWeight.w700,
                      fontFamily: AppStrings.fontFamilyPoppins,
                    ),
                  ),
                ],
              ),
              ListView.builder(
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: latestArr.length,
                itemBuilder: (context, index) {
                  var wObj = latestArr[index];
                  return LatestActivityRow(wObj: wObj);
                },
              ),
              SizedBox(height: media.width * 0.1),
            ],
          ),
        ),
      ),
    );
  }

  Widget getTitles(double value, TitleMeta meta) {
    var style = TextStyle(
      color: AppColor.gray,
      fontWeight: FontWeight.w500,
      fontSize: 13,
      fontFamily: AppStrings.fontFamilyHind,
    );
    final index = value.toInt();
    final labels = _trend.labels;
    final text = index >= 0 && index < labels.length
        ? Text(labels[index], style: style)
        : Text('', style: style);
    return SideTitleWidget(axisSide: meta.axisSide, space: 18, child: text);
  }

  List<BarChartGroupData> showingGroups(double maxY) =>
      List.generate(_trend.values.length, (i) {
        return makeGroupData(
          i,
          _trend.values[i].toDouble(),
          i.isEven ? AppColor.primaryG6 : AppColor.primaryG7,
          isTouched: i == touchedIndex,
          maxY: maxY,
        );
      });

  BarChartGroupData makeGroupData(
    int x,
    double y,
    List<Color> barColor, {
    bool isTouched = false,
    double width = 23,
    double maxY = 20,
    List<int> showTooltips = const [],
  }) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: isTouched ? y + 1 : y,
          gradient: LinearGradient(
            colors: barColor,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          width: width,
          borderSide: isTouched
              ? BorderSide(color: AppColor.primaryColor1)
              : BorderSide(color: AppColor.onPrimary, width: 0),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: maxY,
            color: AppColor.black.withValues(alpha: 0.06),
          ),
        ),
      ],
      showingTooltipIndicators: showTooltips,
    );
  }
}
