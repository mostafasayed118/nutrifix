import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/controller/water_controller.dart';
import 'package:nutrifix/core/settings/locale_controller.dart';
import 'package:nutrifix/core/settings/manual_health_store.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/home/daily_target_store.dart';
import 'package:nutrifix/view/home/widgets/activity_bar_chart.dart';
import 'package:nutrifix/view/home/widgets/activity_progress_header.dart';
import 'package:nutrifix/view/home/widgets/activity_target_card.dart';
import 'package:nutrifix/view/home/widgets/latest_activity_section.dart';
import 'package:nutrifix/view/home/workout_trend.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/providers/workout_schedule_provider.dart';
import 'package:nutrifix/widget/latest_activity_row.dart';

enum _ChartRange { weekly, monthly }

class ActivityTrackerView extends ConsumerStatefulWidget {
  const ActivityTrackerView({super.key});

  @override
  ConsumerState<ActivityTrackerView> createState() =>
      _ActivityTrackerViewState();
}

class _ActivityTrackerViewState extends ConsumerState<ActivityTrackerView> {
  int touchedIndex = -1;

  _ChartRange _range = _ChartRange.weekly;
  int _target = DailyTargetStore.defaultTarget;
  WorkoutTrend _trend = const WorkoutTrend(
    labels: <String>[],
    values: <int>[],
    bucketStarts: <DateTime>[],
    usesCompletion: false,
  );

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

  String _waterLiters() {
    ref.watch(waterProvider);
    final double liters = ref.read(waterProvider.notifier).totalMl / 1000;
    return '${liters.toStringAsFixed(1)}L';
  }

  Future<void> _load() async {
    try {
      await ref.read(workoutScheduleProvider).load();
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
      schedule: ref.read(workoutScheduleProvider),
    );
  }

  void _onRangeChanged(bool monthly) {
    setState(() {
      _range = monthly ? _ChartRange.monthly : _ChartRange.weekly;
      touchedIndex = -1;
      _rebuildTrend();
    });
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

  String _weekdayCompleteLabel(DateTime day) {
    final l10n = ref.read(appLocalizationsProvider);
    switch (day.weekday) {
      case DateTime.monday:
        return l10n.mondayComplete;
      case DateTime.tuesday:
        return l10n.tuesdayComplete;
      case DateTime.wednesday:
        return l10n.wednesdayComplete;
      case DateTime.thursday:
        return l10n.thursdayComplete;
      case DateTime.friday:
        return l10n.fridayComplete;
      case DateTime.saturday:
        return l10n.saturdayComplete;
      default:
        return l10n.sundayComplete;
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

  /// Completed workouts newest first, re-scanned only when the schedule
  /// store changes (the same revision-memo pattern as `home_view`).
  int _completedRevision = -1;
  List<WorkoutScheduleEntry> _completedCache = const <WorkoutScheduleEntry>[];

  List<WorkoutScheduleEntry> get _completedWorkouts {
    final schedule = ref.read(workoutScheduleProvider);
    if (_completedRevision == schedule.revision) {
      return _completedCache;
    }
    final completed = schedule.entries.where((e) => e.done).toList()
      ..sort((a, b) => _momentOf(b).compareTo(_momentOf(a)));
    _completedRevision = schedule.revision;
    _completedCache = completed;
    return completed;
  }

  List<LatestActivityData> _latestActivities(AppLocalizations l10n) {
    final now = DateTime.now();
    return _completedWorkouts.take(3).map((entry) {
      final minutes = math.max(0, now.difference(_momentOf(entry)).inMinutes);
      return LatestActivityData(
        image: 'assets/images/latest_workout_1.png',
        title: entry.title,
        kcal: entry.caloriesKcal?.toString(),
        duration: entry.durationMinutes?.toString(),
        time: l10n.homeMinsAgo(minutes),
      );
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
          backgroundColor: context.appColors.white,
          title: Text(
            AppLocalizations.of(context).todayTarget,
            style: TextStyle(
              color: context.appColors.black,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              fontFamily: AppConstants.fontFamilyBody,
            ),
          ),
          content: TextField(
            controller: _targetController,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: '$_target',
              hintStyle: TextStyle(
                color: context.appColors.gray,
                fontFamily: AppConstants.fontFamilyBody,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context).cancel),
            ),
            TextButton(
              onPressed: () {
                final parsed = int.tryParse(_targetController.text.trim());
                Navigator.pop(context, parsed);
              },
              child: Text(AppLocalizations.of(context).ok),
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
      appBar: context.appBar(
        leading: appBarBackButton(
          margin: const EdgeInsets.all(10),
          onTap: () {
            Navigator.maybePop(context);
          },
        ),
        title: context.appBarTitle(AppLocalizations.of(context).activityTracker,
            fontFamily: AppConstants.fontFamilyBody),
        actions: [
          appBarMoreButton(
            onTap: () {
              AppRoutes.navigateToSelectView(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 35, horizontal: 25),
          child: Column(
            children: [
              ActivityTargetCard(
                waterLiters: _waterLiters(),
                // Manual steps are the only step source; show a
                // placeholder instead of an invented number.
                steps:
                    ManualHealthStore().stepsFor(DateTime.now())?.toString() ??
                        '--',
                onAddTarget: _openTargetDialog,
              ),
              SizedBox(height: media.width * 0.1),
              ActivityProgressHeader(
                target: _target,
                monthly: _range == _ChartRange.monthly,
                onRangeChanged: _onRangeChanged,
              ),
              SizedBox(height: media.width * 0.05),
              ActivityBarChart(
                width: media.width,
                trend: _trend,
                maxY: maxY,
                rangeTarget: _rangeTarget,
                tooltipTitles: _tooltipTitles,
                touchedIndex: touchedIndex,
                onTouched: (index) => setState(() => touchedIndex = index),
              ),
              SizedBox(height: media.width * 0.05),
              LatestActivitySection(items: latestArr),
              SizedBox(height: media.width * 0.1),
            ],
          ),
        ),
      ),
    );
  }
}
