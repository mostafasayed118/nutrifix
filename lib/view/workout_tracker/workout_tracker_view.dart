import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/common/common.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/workout_tracker/add_schedule_view.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/providers/workout_schedule_provider.dart';
import 'package:nutrifix/view/workout_tracker/widgets/workout_tracker_header.dart';
import 'package:nutrifix/view/workout_tracker/widgets/workout_tracker_sections.dart';
import 'package:nutrifix/view/workout_tracker/workout_detail_view.dart';

class WorkoutTrackerView extends ConsumerStatefulWidget {
  const WorkoutTrackerView({super.key});

  @override
  ConsumerState<WorkoutTrackerView> createState() => _WorkoutTrackerViewState();
}

class _WorkoutTrackerViewState extends ConsumerState<WorkoutTrackerView> {
  List<WorkoutScheduleEntry> _entries = const [];

  @override
  void initState() {
    super.initState();
    _entries = ref.read(workoutScheduleProvider).entries;
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    final repository = ref.read(workoutScheduleProvider);
    await repository.load();
    if (!mounted) {
      return;
    }
    setState(() => _entries = repository.entries);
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

  Future<void> _openDetail(Map<String, dynamic> wObj) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WorkoutDetailView(dObj: wObj),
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

  double _chartMaxYFor(List<int> counts) {
    var highest = 1;
    for (final count in counts) {
      if (count > highest) {
        highest = count;
      }
    }
    return highest + 1;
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
    // One pass per series for this build; the chart max reuses the first.
    final weeklyCounts = _weekdayCounts(doneOnly: false);
    final doneCounts = _weekdayCounts(doneOnly: true);
    final chartMaxY = _chartMaxYFor(weeklyCounts);
    final upcomingRows = [for (final entry in upcoming) _upcomingRow(entry)];
    final detailRows = [for (final entry in scheduled) _detailRow(entry)];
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
            const WorkoutTrackerTopBar(),
            if (_entries.isNotEmpty)
              WorkoutChartSliver(
                contentWidth: contentWidth,
                weeklyCounts: weeklyCounts,
                doneCounts: doneCounts,
                chartMaxY: chartMaxY,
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
                    WorkoutDailyScheduleCard(
                      onCheck: () async {
                        await AppRoutes.navigate(
                            context, AppRoutes.workoutSchedule);
                        await _loadEntries();
                      },
                    ),
                    SizedBox(height: contentWidth * 0.05),
                    WorkoutUpcomingSection(
                      l10n: l10n,
                      contentWidth: contentWidth,
                      hasScheduled: scheduled.isNotEmpty,
                      upcomingRows: upcomingRows,
                      detailRows: detailRows,
                      onAddSchedule: _openAddSchedule,
                      onOpenDetail: _openDetail,
                    ),
                    SizedBox(height: contentWidth * 0.02),
                    WorkoutPlanGeneratorSection(
                      l10n: l10n,
                      onPressed: () {
                        AppRoutes.navigate(context, AppRoutes.workoutHomePage);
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
}
