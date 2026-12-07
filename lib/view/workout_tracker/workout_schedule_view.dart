import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/common/common.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/ui/app_feedback.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/workout_tracker/add_schedule_view.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/providers/workout_schedule_provider.dart';
import 'package:nutrifix/widget/normal_button.dart';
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
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.transparent,
          contentPadding: EdgeInsets.zero,
          content: Container(
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
            decoration: BoxDecoration(
              color: AppColor.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Semantics(
                      button: true,
                      label: l10n.close,
                      child: ExcludeSemantics(
                        child: InkWell(
                          onTap: () {
                            Navigator.pop(dialogContext);
                          },
                          child: Container(
                            margin: const EdgeInsets.all(8),
                            height: 40,
                            width: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Image.asset(
                              AppAssets.closeIcon,
                              width: 30,
                              height: 30,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Text(
                      AppStrings.workoutSchedule,
                      style: TextStyle(
                        color: AppColor.black,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        fontFamily: AppStrings.fontFamilyPoppins,
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: l10n.profileEditButton,
                      child: ExcludeSemantics(
                        child: InkWell(
                          onTap: () async {
                            Navigator.pop(dialogContext);
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AddScheduleView(
                                    date: entry.date, entry: entry),
                              ),
                            );
                            await _loadEntries();
                          },
                          child: Container(
                            margin: const EdgeInsets.all(8),
                            height: 40,
                            width: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.edit_outlined,
                              color: AppColor.gray,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: l10n.workoutDeleteSchedule,
                      child: ExcludeSemantics(
                        child: InkWell(
                          onTap: () async {
                            await _delete(entry, dialogContext);
                          },
                          child: Container(
                            margin: const EdgeInsets.all(8),
                            height: 40,
                            width: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.delete_outline,
                              color: AppColor.gray,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Text(
                  entry.title,
                  style: TextStyle(
                    color: AppColor.black,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    fontFamily: AppStrings.fontFamilyPoppins,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Image.asset(
                      AppAssets.clockIcon,
                      height: 20,
                      width: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "${_dayLabel(entry)} | ${_timeLabel(entry)}",
                      style: TextStyle(
                        color: AppColor.gray,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                if (entry.done) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        size: 18,
                        color: AppColor.primaryText,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        AppStrings.done,
                        style: TextStyle(
                          color: AppColor.primaryText,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 15),
                NormalButton(
                  textColor: AppColor.primaryText,
                  text: entry.done ? AppStrings.done : AppStrings.markAsDone,
                  onPressed: () async {
                    await _markDone(entry, dialogContext);
                  },
                  backgroundColor: AppColor.white,
                  widthSize: 200,
                  heightSize: 50,
                  borderColor: AppColor.primaryText,
                  fontSize: 20,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    final l10n = AppLocalizations.of(context);
    final dayEntries =
        ref.watch(workoutScheduleProvider).byDate(_selectedDateAppBBar);
    return Scaffold(
      appBar: appBar(
        leading: appBarBackButton(
          semanticLabel: l10n.back,
          onTap: () {
            Navigator.pop(context);
          },
        ),
        title: appBarTitle(AppStrings.workoutSchedule),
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
            child: dayEntries.isEmpty
                ? _buildEmptyState(l10n)
                : SizedBox(
                    width: media.width,
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        var availWidth =
                            (media.width - (80 + 40)).clamp(80.0, 520.0);
                        var slotArr = dayEntries.where((entry) {
                          return entry.hour == index;
                        }).toList();

                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          height: 40,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 80,
                                child: Text(
                                  getTime(index * 60),
                                  style: TextStyle(
                                    color: AppColor.black,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              if (slotArr.isNotEmpty)
                                Expanded(
                                  child: Stack(
                                    alignment: Alignment.centerLeft,
                                    children: slotArr.map((entry) {
                                      var pos = (entry.minute / 60) * 2 - 1;

                                      return Align(
                                        alignment: Alignment(pos, 0),
                                        child: InkWell(
                                          onTap: () {
                                            _showEntryDialog(entry);
                                          },
                                          child: Container(
                                            height: 35,
                                            width: availWidth * 0.6,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                            ),
                                            alignment: Alignment.centerLeft,
                                            decoration: BoxDecoration(
                                              color: AppColor.white,
                                              borderRadius:
                                                  BorderRadius.circular(17.5),
                                              border: Border.all(
                                                color: AppColor.primaryText,
                                                width: 1,
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    "${entry.title}, ${_timeLabel(entry)}",
                                                    maxLines: 1,
                                                    style: TextStyle(
                                                      color:
                                                          AppColor.primaryText,
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      fontFamily: AppStrings
                                                          .fontFamilyPoppins,
                                                    ),
                                                  ),
                                                ),
                                                if (entry.done)
                                                  Icon(
                                                    Icons.check_circle,
                                                    size: 16,
                                                    color: AppColor.primaryText,
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                      separatorBuilder: (context, index) {
                        return Divider(
                          color: AppColor.divider,
                          height: 1,
                        );
                      },
                      itemCount: 24,
                    ),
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
                  colors: AppColor.primaryG1,
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
                borderRadius: BorderRadius.circular(27.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColor.shadow,
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Icon(Icons.add, size: 20, color: AppColor.onPrimary),
            ),
          ),
        ),
      ),
    );
  }
}
