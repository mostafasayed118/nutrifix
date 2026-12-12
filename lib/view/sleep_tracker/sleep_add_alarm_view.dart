import 'package:animated_toggle_switch/animated_toggle_switch.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/ui/app_feedback.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/notification/local_notification_service.dart';
import 'package:nutrifix/view/sleep_tracker/models/sleep_alarm.dart';
import 'package:nutrifix/view/sleep_tracker/providers/sleep_alarm_provider.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_alarm_scheduler.dart';
import 'package:nutrifix/widget/icon_title_next_row.dart';
import 'package:nutrifix/widget/normal_button.dart';

class SleepAddAlarmView extends ConsumerStatefulWidget {
  final DateTime date;

  /// When set, the form edits this alarm instead of creating a new one:
  /// fields are pre-filled and saving updates it in place, preserving its id
  /// (and therefore every notification id) and its enabled flag.
  final SleepAlarm? alarm;
  const SleepAddAlarmView({super.key, required this.date, this.alarm});

  @override
  ConsumerState<SleepAddAlarmView> createState() => _SleepAddAlarmViewState();
}

class _SleepAddAlarmViewState extends ConsumerState<SleepAddAlarmView> {
  bool positive = false;
  bool _saving = false;
  TimeOfDay _bedtime = const TimeOfDay(hour: 21, minute: 0);
  TimeOfDay _wakeTime = const TimeOfDay(hour: 5, minute: 10);
  final Set<int> _days = {1, 2, 3, 4, 5, 6, 7};

  @override
  void initState() {
    super.initState();
    final editing = widget.alarm;
    if (editing != null) {
      _bedtime = TimeOfDay(hour: editing.bedHour, minute: editing.bedMinute);
      _wakeTime = TimeOfDay(hour: editing.wakeHour, minute: editing.wakeMinute);
      // An empty day list means every day (see SleepAlarm), so seeding all
      // seven chips is semantically identical when saved back.
      _days
        ..clear()
        ..addAll(
            editing.days.isEmpty ? const [1, 2, 3, 4, 5, 6, 7] : editing.days);
      positive = editing.vibrate;
    }
    ref.read(sleepAlarmProvider).load();
  }

  Future<void> _pickTime({required bool bed}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: bed ? _bedtime : _wakeTime,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      if (bed) {
        _bedtime = picked;
      } else {
        _wakeTime = picked;
      }
    });
  }

  String get _durationLabel {
    final bed = _bedtime.hour * 60 + _bedtime.minute;
    final wake = _wakeTime.hour * 60 + _wakeTime.minute;
    final minutes = wake > bed ? wake - bed : 1440 - bed + wake;
    return AppLocalizations.of(
      context,
    ).sleepDuration(minutes ~/ 60, minutes % 60);
  }

  Future<void> _save() async {
    if (_saving) {
      return;
    }
    setState(() => _saving = true);
    try {
      final repository = ref.read(sleepAlarmProvider);
      await repository.load();
      final editing = widget.alarm;
      if (editing != null) {
        await _saveEdit(editing);
        return;
      }
      final alarm = SleepAlarm(
        id: repository.nextId,
        bedHour: _bedtime.hour,
        bedMinute: _bedtime.minute,
        wakeHour: _wakeTime.hour,
        wakeMinute: _wakeTime.minute,
        days: _days.toList()..sort(),
        vibrate: positive,
      );
      try {
        await SleepAlarmScheduler.schedule(
          alarm,
          mounted ? AppLocalizations.of(context) : null,
        );
      } catch (error) {
        if (!mounted) {
          return;
        }
        final l10n = AppLocalizations.of(context);
        showAppMessage(
          error is LocalTimeZoneUnavailableException
              ? l10n.notificationTimeZoneUnavailable
              : l10n.sleepCouldNotScheduleAlarm,
          success: false,
        );
        return;
      }
      try {
        await repository.add(alarm);
      } catch (error) {
        AppLogger.error('_SleepAddAlarmViewState._save', error);
        // With no stored alarm nothing would ever cancel the OS alarms that
        // were just scheduled, so drop them before reporting the failure.
        try {
          await SleepAlarmScheduler.cancel(alarm);
        } catch (cancelError) {
          AppLogger.error(
            '_SleepAddAlarmViewState._save cancel',
            cancelError,
          );
        }
        if (!mounted) {
          return;
        }
        showAppMessage(
          AppLocalizations.of(context).sleepCouldNotUpdateAlarm,
          success: false,
        );
        return;
      }
      if (mounted) {
        Navigator.pop(context);
      }
    } finally {
      _saving = false;
      if (mounted) {
        setState(() {});
      }
    }
  }

  /// Saves an edit of [editing]: persist first, then cancel the OLD alarm's
  /// schedule (its day set decides which notification ids exist, so days the
  /// edit removes are wiped too), then schedule the updated alarm when it is
  /// enabled. copyWith preserves id and enabled, so notification ids and the
  /// on/off state survive the edit. Any failure rolls the store back and
  /// best-effort reschedules the old alarm.
  Future<void> _saveEdit(SleepAlarm editing) async {
    final updated = editing.copyWith(
      bedHour: _bedtime.hour,
      bedMinute: _bedtime.minute,
      wakeHour: _wakeTime.hour,
      wakeMinute: _wakeTime.minute,
      days: _days.toList()..sort(),
      vibrate: positive,
    );
    try {
      await ref.read(sleepAlarmProvider).update(updated);
    } catch (_) {
      if (!mounted) {
        return;
      }
      showAppMessage(
        AppLocalizations.of(context).sleepCouldNotUpdateAlarm,
        success: false,
      );
      return;
    }
    try {
      await SleepAlarmScheduler.cancel(editing);
      if (updated.enabled) {
        await SleepAlarmScheduler.schedule(
          updated,
          mounted ? AppLocalizations.of(context) : null,
        );
      }
    } catch (error) {
      try {
        await ref.read(sleepAlarmProvider).update(editing);
      } catch (rollbackError) {
        AppLogger.error(
            '_SleepAddAlarmViewState._saveEdit rollback', rollbackError);
      }
      if (editing.enabled) {
        try {
          await SleepAlarmScheduler.schedule(
            editing,
            mounted ? AppLocalizations.of(context) : null,
          );
        } catch (rollbackError) {
          AppLogger.error(
            '_SleepAddAlarmViewState._saveEdit reschedule',
            rollbackError,
          );
        }
      }
      if (!mounted) {
        return;
      }
      final l10n = AppLocalizations.of(context);
      showAppMessage(
        error is LocalTimeZoneUnavailableException
            ? l10n.notificationTimeZoneUnavailable
            : l10n.sleepCouldNotScheduleAlarm,
        success: false,
      );
      return;
    }
    if (mounted) {
      Navigator.pop(context);
    }
  }

  List<String> _dayLabels(AppLocalizations l10n) => [
        l10n.sleepDayMon,
        l10n.sleepDayTue,
        l10n.sleepDayWed,
        l10n.sleepDayThu,
        l10n.sleepDayFri,
        l10n.sleepDaySat,
        l10n.sleepDaySun,
      ];

  Widget _dayChip(int day, AppLocalizations l10n) {
    final selected = _days.contains(day);
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () {
        setState(() {
          if (selected) {
            if (_days.length > 1) {
              _days.remove(day);
            }
          } else {
            _days.add(day);
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? context.appColors.primarySurface
              : context.appColors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: context.appColors.primaryColor1.withValues(alpha: 0.4),
          ),
        ),
        child: Text(
          _dayLabels(l10n)[day - 1],
          style: TextStyle(
            color:
                selected ? context.appColors.onPrimary : context.appColors.gray,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            fontFamily: AppConstants.fontFamilyBody,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: context.appBar(
        leading: appBarBackButton(
          onTap: () {
            Navigator.pop(context);
          },
        ),
        title: context.appBarTitle(
          widget.alarm != null ? l10n.profileEditButton : l10n.addAlarm,
          fontSize: 16,
          fontFamily: AppConstants.fontFamilyBody,
        ),
        actions: [
          appBarMoreButton(
            onTap: () {
              AppRoutes.navigateToSelectView(context);
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 15,
                  horizontal: 25,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    IconTitleNextRow(
                      icon: "assets/images/Bed_Add.png",
                      title: l10n.bedtime,
                      time: formatAlarmTime(
                        _bedtime.hour,
                        _bedtime.minute,
                      ),
                      color: context.appColors.gray,
                      onPressed: () => _pickTime(bed: true),
                    ),
                    const SizedBox(height: 10),
                    IconTitleNextRow(
                      icon: "assets/images/HoursTime.png",
                      title: l10n.sleepHoursOfSleep,
                      time: _durationLabel,
                      color: context.appColors.gray,
                    ),
                    const SizedBox(height: 10),
                    IconTitleNextRow(
                      icon: "assets/images/alarm.png",
                      title: l10n.wakeUp,
                      time: formatAlarmTime(
                        _wakeTime.hour,
                        _wakeTime.minute,
                      ),
                      color: context.appColors.gray,
                      onPressed: () => _pickTime(bed: false),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        color: context.appColors.lightGray,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 3,
                              bottom: 8,
                            ),
                            child: Text(
                              l10n.repeat,
                              style: TextStyle(
                                color: context.appColors.gray,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                fontFamily: AppConstants.fontFamilyBody,
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              for (var day = 1; day <= 4; day++) ...[
                                if (day > 1) const SizedBox(width: 6),
                                Expanded(child: _dayChip(day, l10n)),
                              ],
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              for (var day = 5; day <= 7; day++) ...[
                                if (day > 5) const SizedBox(width: 6),
                                Expanded(child: _dayChip(day, l10n)),
                              ],
                              const SizedBox(width: 6),
                              const Expanded(child: SizedBox.shrink()),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: context.appColors.lightGray,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const SizedBox(width: 15),
                          Container(
                            width: 30,
                            height: 30,
                            alignment: Alignment.center,
                            child: Image.asset(
                              "assets/images/Vibrate.png",
                              width: 18,
                              height: 18,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.sleepVibrateWhenAlarmSound,
                              style: TextStyle(
                                color: context.appColors.gray,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          GestureDetector(
                            key: const ValueKey('sleep-vibrate-toggle-hit'),
                            behavior: HitTestBehavior.opaque,
                            onTap: () => setState(() => positive = !positive),
                            child: SizedBox(
                              height: 48,
                              child: Center(
                                child: Transform.scale(
                                  scale: 0.7,
                                  child: CustomAnimatedToggleSwitch<bool>(
                                    current: positive,
                                    values: const [false, true],
                                    dif: 0.0,
                                    indicatorSize: const Size.square(30.0),
                                    animationDuration: const Duration(
                                      milliseconds: 200,
                                    ),
                                    animationCurve: Curves.linear,
                                    onChanged: (b) =>
                                        setState(() => positive = b),
                                    iconBuilder: (context, local, global) {
                                      return const SizedBox();
                                    },
                                    defaultCursor: SystemMouseCursors.click,
                                    onTap: () =>
                                        setState(() => positive = !positive),
                                    iconsTappable: false,
                                    wrapperBuilder: (context, global, child) {
                                      return Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Positioned(
                                            left: 10.0,
                                            right: 10.0,
                                            height: 30.0,
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(
                                                color: positive
                                                    ? context
                                                        .appColors.primaryColor1
                                                    : context.appColors.gray
                                                        .withValues(
                                                        alpha: 0.3,
                                                      ),
                                                borderRadius:
                                                    const BorderRadius.all(
                                                  Radius.circular(50.0),
                                                ),
                                              ),
                                            ),
                                          ),
                                          child,
                                        ],
                                      );
                                    },
                                    foregroundIndicatorBuilder:
                                        (context, global) {
                                      return SizedBox.fromSize(
                                        size: const Size(10, 10),
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            color: context.appColors.white,
                                            borderRadius:
                                                const BorderRadius.all(
                                              Radius.circular(50.0),
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: context.appColors.shadow,
                                                spreadRadius: 0.05,
                                                blurRadius: 1.1,
                                                offset: const Offset(0.0, 0.8),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    NormalButton(
                      textColor: context.appColors.primaryText,
                      text: widget.alarm != null ? l10n.save : l10n.add,
                      onPressed: _saving ? () {} : _save,
                      backgroundColor: context.appColors.white,
                      widthSize: 315,
                      heightSize: 60,
                      borderColor: context.appColors.primaryText,
                      fontSize: 18,
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
