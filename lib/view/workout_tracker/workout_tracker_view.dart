import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:nutrifix/common/common.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/river_workout/features/views/home_page_workout.dart';
import 'package:nutrifix/view/main_tab/select_view.dart';
import 'package:nutrifix/view/workout_tracker/add_schedule_view.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/workout_detail_view.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_store.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_view.dart';
import 'package:nutrifix/widget/generate_plans.dart';
import 'package:nutrifix/widget/normal_button.dart';
import 'package:nutrifix/widget/upcoming_workout_row.dart';
import 'package:nutrifix/widget/what_train_row.dart';

class WorkoutTrackerView extends StatefulWidget {
  const WorkoutTrackerView({super.key});

  @override
  State<WorkoutTrackerView> createState() => _WorkoutTrackerViewState();
}

class _WorkoutTrackerViewState extends State<WorkoutTrackerView> {
  List<WorkoutScheduleEntry> _entries = const [];

  @override
  void initState() {
    super.initState();
    _entries = WorkoutScheduleStore.entries;
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    await WorkoutScheduleStore.load();
    if (!mounted) {
      return;
    }
    setState(() => _entries = WorkoutScheduleStore.entries);
  }

  Future<void> _openAddSchedule() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddScheduleView(date: DateTime.now()),
      ),
    );
    await _loadEntries();
  }

  String _dayLabel(WorkoutScheduleEntry entry) {
    final l10n = AppLocalizations.of(context);
    if (entry.date.isToday) {
      return l10n.workoutToday;
    }
    if (entry.date.isTomorrow) {
      return l10n.workoutTomorrow;
    }
    return dateToString(entry.date, formatStr: 'E');
  }

  String _timeLabel(WorkoutScheduleEntry entry) {
    return getTime(entry.hour * 60 + entry.minute, formatStr: 'h:mm a');
  }

  static int _compareEntries(WorkoutScheduleEntry a, WorkoutScheduleEntry b) {
    final dateCompare = a.date.compareTo(b.date);
    if (dateCompare != 0) {
      return dateCompare;
    }
    final hourCompare = a.hour.compareTo(b.hour);
    if (hourCompare != 0) {
      return hourCompare;
    }
    return a.minute.compareTo(b.minute);
  }

  List<WorkoutScheduleEntry> get _allSorted =>
      [..._entries]..sort(_compareEntries);

  List<WorkoutScheduleEntry> get _upcoming {
    final now = DateTime.now();
    final upcoming = _entries.where((entry) {
      final when = DateTime(
        entry.date.year,
        entry.date.month,
        entry.date.day,
        entry.hour,
        entry.minute,
      );
      return !entry.done && !when.isBefore(now);
    }).toList()
      ..sort(_compareEntries);
    return upcoming;
  }

  Map<String, String> _upcomingRow(WorkoutScheduleEntry entry) {
    return {
      'image': 'assets/images/Workout_Pic.png',
      'title': entry.title,
      'time': '${_dayLabel(entry)}, ${_timeLabel(entry)}',
    };
  }

  Map<String, dynamic> _detailRow(WorkoutScheduleEntry entry) {
    final day = _dayLabel(entry);
    final time = _timeLabel(entry);
    return {
      'id': entry.id,
      'image': 'assets/images/Workout_Pic.png',
      'title': entry.title,
      'exercises': day,
      'time': time,
      'schedule': '$day, $time',
      if (entry.durationMinutes != null) 'duration': entry.durationMinutes,
      if (entry.caloriesKcal != null) 'calories': entry.caloriesKcal,
      if (entry.exercises.isNotEmpty)
        'exerciseList': entry.exercises.map((e) => e.toJson()).toList(),
      if (entry.equipment.isNotEmpty) 'equipment': entry.equipment,
      if (entry.difficulty != null) 'difficulty': entry.difficulty,
    };
  }

  List<int> _weekdayCounts({required bool doneOnly}) {
    final counts = List<int>.filled(7, 0);
    for (final entry in _entries) {
      if (doneOnly && !entry.done) {
        continue;
      }
      counts[entry.date.weekday % 7]++;
    }
    return counts;
  }

  double get _chartMaxY {
    var highest = 1;
    for (final count in _weekdayCounts(doneOnly: false)) {
      if (count > highest) {
        highest = count;
      }
    }
    return highest + 1;
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Column(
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
          onPressed: _openAddSchedule,
          backgroundColor: AppColor.white,
          widthSize: 180,
          heightSize: 50,
          borderColor: AppColor.primaryText,
          fontSize: 18,
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    final contentWidth = Responsive.of(context).contentMaxWidth.isFinite &&
            media.width > Responsive.of(context).contentMaxWidth
        ? Responsive.of(context).contentMaxWidth
        : media.width;
    final l10n = AppLocalizations.of(context);
    final upcoming = _upcoming;
    final scheduled = _allSorted;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: AppColor.primaryG1,
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
        ),
      ),
      child: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              backgroundColor: Colors.transparent,
              centerTitle: true,
              elevation: 0,
              // pinned: true,
              leading: InkWell(
                onTap: () {
                  Navigator.pop(context);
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
                AppStrings.workoutTracker,
                style: TextStyle(
                  color: AppColor.onPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  fontFamily: AppStrings.fontFamilyPoppins,
                ),
              ),
              actions: [
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SelectView(),
                      ),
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
            if (_entries.isNotEmpty)
              SliverAppBar(
                backgroundColor: Colors.transparent,
                centerTitle: true,
                elevation: 0,
                leadingWidth: 0,
                leading: const SizedBox(),
                expandedHeight: (contentWidth * 0.5).clamp(200.0, 320.0),
                flexibleSpace: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  height: (contentWidth * 0.5).clamp(200.0, 320.0),
                  width: double.maxFinite,
                  child: LineChart(
                    LineChartData(
                      lineTouchData: const LineTouchData(enabled: false),
                      lineBarsData: lineBarsData1,
                      minY: 0,
                      maxY: _chartMaxY,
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
                        horizontalInterval: 1,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: AppColor.white.withValues(alpha: 0.15),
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
              ),
          ];
        },
        body: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: AppColor.backgroundColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(25),
              topRight: Radius.circular(25),
            ),
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SingleChildScrollView(
              // This tab root has no app bar, so it owns the status-bar inset;
              // the value is zero on non-edge-to-edge devices.
              padding: EdgeInsets.only(
                top: MediaQuery.viewPaddingOf(context).top,
              ),
              child: CenteredContent(
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 50,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColor.gray.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    SizedBox(height: contentWidth * 0.05),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 15,
                        horizontal: 15,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.primaryColor4.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              AppStrings.dailyWorkout,
                              style: TextStyle(
                                color: AppColor.black,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                fontFamily: AppStrings.fontFamilyBody,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          NormalButton(
                            textColor: AppColor.primaryText,
                            text: AppStrings.check,
                            onPressed: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const WorkoutScheduleView(),
                                ),
                              );
                              await _loadEntries();
                            },
                            backgroundColor: AppColor.white,
                            widthSize: 72,
                            heightSize: 32,
                            borderColor: AppColor.primaryText,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: contentWidth * 0.05),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppStrings.upcomingWorkout,
                          style: TextStyle(
                            color: AppColor.black,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            fontFamily: AppStrings.fontFamilyPoppins,
                          ),
                        ),
                      ],
                    ),
                    if (scheduled.isEmpty)
                      _buildEmptyState(l10n)
                    else ...[
                      if (upcoming.isNotEmpty)
                        ListView.builder(
                          padding: EdgeInsets.zero,
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: upcoming.length,
                          itemBuilder: (context, index) {
                            return UpcomingWorkoutRow(
                              wObj: _upcomingRow(upcoming[index]),
                            );
                          },
                        ),
                      SizedBox(height: contentWidth * 0.05),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppStrings.whatDoYouWant,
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
                        itemCount: scheduled.length,
                        itemBuilder: (context, index) {
                          final wObj = _detailRow(scheduled[index]);
                          return InkWell(
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      WorkoutDetailView(dObj: wObj),
                                ),
                              );
                              await _loadEntries();
                            },
                            child: WhatTrainRow(wObj: wObj),
                          );
                        },
                      ),
                    ],
                    SizedBox(height: contentWidth * 0.02),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.workoutPlanGenerator,
                          style: TextStyle(
                            color: AppColor.black,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            fontFamily: AppStrings.fontFamilyPoppins,
                          ),
                        ),
                      ],
                    ),
                    PlanGeneratorWidget(
                      titleText: l10n.workoutPlanGenerator,
                      subTitleText: l10n.workoutCustomizedPlans,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) {
                              return const HomePageWorkout();
                            },
                          ),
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
      ),
    );
  }

  List<LineChartBarData> get lineBarsData1 => [
        _barData(_weekdayCounts(doneOnly: false), AppColor.white, 4),
        _barData(
          _weekdayCounts(doneOnly: true),
          AppColor.white.withValues(alpha: 0.5),
          2,
        ),
      ];

  LineChartBarData _barData(List<int> counts, Color color, double width) {
    return LineChartBarData(
      isCurved: true,
      color: color,
      barWidth: width,
      isStrokeCapRound: true,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(show: false),
      spots: [
        for (var index = 0; index < counts.length; index++)
          FlSpot((index + 1).toDouble(), counts[index].toDouble()),
      ],
    );
  }

  SideTitles get rightTitles => SideTitles(
        getTitlesWidget: rightTitleWidgets,
        showTitles: true,
        interval: 1,
        reservedSize: 24,
      );

  Widget rightTitleWidgets(double value, TitleMeta meta) {
    return Text(
      value.toInt().toString(),
      style: TextStyle(
        color: AppColor.white,
        fontSize: 12,
        fontFamily: AppStrings.fontFamilyBody,
        fontWeight: FontWeight.w500,
      ),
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
      color: AppColor.white,
      fontSize: 12,
      fontFamily: AppStrings.fontFamilyBody,
      fontWeight: FontWeight.w500,
    );
    Widget text;
    switch (value.toInt()) {
      case 1:
        text = Text(AppStrings.sunday, style: style);
        break;
      case 2:
        text = Text(AppStrings.monday, style: style);
        break;
      case 3:
        text = Text(AppStrings.tuesday, style: style);
        break;
      case 4:
        text = Text(AppStrings.wednesday, style: style);
        break;
      case 5:
        text = Text(AppStrings.thursday, style: style);
        break;
      case 6:
        text = Text(AppStrings.friday, style: style);
        break;
      case 7:
        text = Text(AppStrings.saturday, style: style);
        break;
      default:
        text = const Text('');
        break;
    }

    return SideTitleWidget(axisSide: meta.axisSide, space: 10, child: text);
  }
}
