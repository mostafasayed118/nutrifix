import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/common/common.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/ui/app_feedback.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/workout_tracker/add_schedule_view.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/providers/workout_schedule_provider.dart';
import 'package:nutrifix/view/workout_tracker/widgets/workout_day_timeline.dart';
import 'package:nutrifix/view/workout_tracker/widgets/workout_entry_dialog.dart';
import 'package:nutrifix/widget/week_date_strip.dart';

class WorkoutScheduleView extends ConsumerStatefulWidget {
  const WorkoutScheduleView({super.key});

  @override
  ConsumerState<WorkoutScheduleView> createState() =>
      _WorkoutScheduleViewState();
}

class _WorkoutScheduleViewState extends ConsumerState<WorkoutScheduleView> {
  late DateTime _selectedDateAppBBar;

  @override
  void initState() {
    super.initState();
    _selectedDateAppBBar = DateTime.now();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    await ref.read(workoutScheduleProvider).load();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openAddSchedule() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddScheduleView(date: _selectedDateAppBBar),
      ),
    );
    await _loadEntries();
  }

  String _timeLabel(WorkoutScheduleEntry entry) {
    return getTime(entry.hour * 60 + entry.minute, formatStr: "h:mm a");
  }

  String _dayLabel(WorkoutScheduleEntry entry) {
    final l10n = AppLocalizations.of(context);
    if (entry.date.isToday) {
      return l10n.workoutToday;
    }
    if (entry.date.isTomorrow) {
      return l10n.workoutTomorrow;
    }
    return dateToString(entry.date, formatStr: "E");
  }

  Future<void> _markDone(
    WorkoutScheduleEntry entry,
    BuildContext dialogContext,
  ) async {
    try {
      await ref
          .read(workoutScheduleProvider)
          .update(entry.copyWith(done: true));
    } catch (_) {
      // Keep the dialog open so the user can retry or close it themselves.
      if (!mounted) {
        return;
      }
      showAppMessage(
        AppLocalizations.of(context).errorMessage,
        success: false,
      );
      return;
    }
    if (dialogContext.mounted) {
      Navigator.pop(dialogContext);
    }
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _delete(
    WorkoutScheduleEntry entry,
    BuildContext dialogContext,
  ) async {
    try {
      await ref.read(workoutScheduleProvider).remove(entry.id);
    } catch (_) {
      if (!mounted) {
        return;
      }
      showAppMessage(
        AppLocalizations.of(context).errorMessage,
        success: false,
      );
      return;
    }
    if (dialogContext.mounted) {
      Navigator.pop(dialogContext);
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _showEntryDialog(WorkoutScheduleEntry entry) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return WorkoutEntryDialog(
          entry: entry,
          dayLabel: _dayLabel(entry),
          timeLabel: _timeLabel(entry),
          onClose: () => Navigator.pop(dialogContext),
          onMarkDone: () => _markDone(entry, dialogContext),
          onEdit: () => _editEntry(entry, dialogContext),
          onDelete: () => _delete(entry, dialogContext),
        );
      },
    );
  }

  Future<void> _editEntry(
    WorkoutScheduleEntry entry,
    BuildContext dialogContext,
  ) async {
    Navigator.pop(dialogContext);
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddScheduleView(date: entry.date, entry: entry),
      ),
    );
    await _loadEntries();
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    final l10n = AppLocalizations.of(context);
    final dayEntries =
        ref.watch(workoutScheduleProvider).byDate(_selectedDateAppBBar);
    return Scaffold(
      appBar: context.appBar(
        leading: appBarBackButton(
          semanticLabel: l10n.back,
          onTap: () {
            Navigator.pop(context);
          },
        ),
        title:
            context.appBarTitle(AppLocalizations.of(context).workoutSchedule),
        actions: [
          appBarMoreButton(
            semanticLabel: l10n.workoutMoreOptions,
            onTap: () {
              AppRoutes.navigateToSelectView(context);
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WeekDateStrip(
            selectedDate: _selectedDateAppBBar,
            onDateSelected: (date) {
              setState(() {
                _selectedDateAppBBar = date;
              });
            },
          ),
          Expanded(
            child: WorkoutDayTimeline(
              entries: dayEntries,
              width: media.width,
              onAddSchedule: _openAddSchedule,
              onEntryTap: _showEntryDialog,
              timeLabel: _timeLabel,
            ),
          ),
        ],
      ),
      floatingActionButton: Semantics(
        button: true,
        label: l10n.workoutAddScheduleSemantics,
        child: ExcludeSemantics(
          child: InkWell(
            onTap: _openAddSchedule,
            child: Container(
              width: 55,
              height: 55,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: context.appColors.primaryG1,
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
                borderRadius: BorderRadius.circular(27.5),
                boxShadow: [
                  BoxShadow(
                    color: context.appColors.shadow,
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child:
                  Icon(Icons.add, size: 20, color: context.appColors.onPrimary),
            ),
          ),
        ),
      ),
    );
  }
}
