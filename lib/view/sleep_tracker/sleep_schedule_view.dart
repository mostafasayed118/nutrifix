import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/sleep_tracker/learn_more.dart';
import 'package:nutrifix/widget/normal_button.dart';
import 'package:flutter/material.dart';
import 'package:simple_animation_progress_bar/simple_animation_progress_bar.dart';

import '../../core/helper/show_snack_bar.dart';
import '../../core/utils/app_colors.dart';
import '../../notification/local_notification_service.dart';
import '../../widget/week_date_strip.dart';
import '../main_tab/select_view.dart';
import 'models/sleep_alarm.dart';
import 'sleep_add_alarm_view.dart';
import 'sleep_alarm_scheduler.dart';
import 'sleep_alarm_store.dart';

class SleepScheduleView extends StatefulWidget {
  const SleepScheduleView({super.key});

  @override
  State<SleepScheduleView> createState() => _SleepScheduleViewState();
}

class _SleepScheduleViewState extends State<SleepScheduleView> {
  late DateTime _selectedDateAppBBar;

  List<SleepAlarm> _alarms = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _selectedDateAppBBar = DateTime.now();
    _loadAlarms();
  }

  Future<void> _loadAlarms() async {
    await SleepAlarmStore.load();
    if (!mounted) {
      return;
    }
    setState(() {
      _alarms = SleepAlarmStore.alarms;
      _loading = false;
    });
  }

  Future<void> _openAddAlarm() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SleepAddAlarmView(date: _selectedDateAppBBar),
      ),
    );
    if (!mounted) {
      return;
    }
    setState(() => _alarms = SleepAlarmStore.alarms);
  }

  Future<void> _toggleAlarm(SleepAlarm alarm, bool enabled) async {
    final updated = alarm.copyWith(enabled: enabled);
    try {
      await SleepAlarmStore.update(updated);
    } catch (_) {
      if (!mounted) {
        return;
      }
      showSnackBar(
        context,
        AppLocalizations.of(context).sleepCouldNotUpdateAlarm,
        AppColor.red,
      );
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() => _alarms = SleepAlarmStore.alarms);
    try {
      if (enabled) {
        await SleepAlarmScheduler.schedule(updated);
      } else {
        await SleepAlarmScheduler.cancel(updated);
      }
    } catch (error) {
      try {
        await SleepAlarmStore.update(alarm);
      } catch (rollbackError) {
        AppLogger.error(
          '_SleepScheduleViewState._toggleAlarm rollback',
          rollbackError,
        );
      }
      if (!mounted) {
        return;
      }
      setState(() => _alarms = SleepAlarmStore.alarms);
      final l10n = AppLocalizations.of(context);
      showSnackBar(
        context,
        error is LocalTimeZoneUnavailableException
            ? l10n.notificationTimeZoneUnavailable
            : l10n.sleepCouldNotUpdateAlarm,
        AppColor.red,
      );
    }
  }

  Future<void> _deleteAlarm(SleepAlarm alarm) async {
    try {
      await SleepAlarmScheduler.cancel(alarm);
    } catch (error) {
      AppLogger.error('_SleepScheduleViewState._deleteAlarm', error);
      if (!mounted) {
        return;
      }
      showSnackBar(
        context,
        AppLocalizations.of(context).sleepCouldNotUpdateAlarm,
        AppColor.red,
      );
      return;
    }
    try {
      await SleepAlarmStore.remove(alarm.id);
    } catch (_) {
      if (!mounted) {
        return;
      }
      showSnackBar(
        context,
        AppLocalizations.of(context).sleepCouldNotUpdateAlarm,
        AppColor.red,
      );
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() => _alarms = SleepAlarmStore.alarms);
  }

  /// Ideal night used by the schedule header card (8 h 30 m).
  static const int _idealSleepMinutes = 8 * 60 + 30;

  /// The alarm that governs tonight's sleep.
  ///
  /// Mirrors the enabled/day rules already used by `DashboardStats`: disabled
  /// alarms never count, and a day list only matches today when it repeats
  /// every day or names today's weekday. The nearest upcoming bedtime wins.
  static SleepAlarm? _tonightAlarm(Iterable<SleepAlarm> alarms, DateTime now) {
    final today = now.weekday;
    final nowMinutes = now.hour * 60 + now.minute;
    SleepAlarm? tonight;
    var nearestWait = 0;
    for (final alarm in alarms) {
      if (!alarm.enabled) {
        continue;
      }
      final days = alarm.days;
      if (days.isNotEmpty && days.length != 7 && !days.contains(today)) {
        continue;
      }
      final bed = alarm.bedHour * 60 + alarm.bedMinute;
      final wait =
          bed >= nowMinutes ? bed - nowMinutes : 1440 - nowMinutes + bed;
      if (tonight == null || wait < nearestWait) {
        tonight = alarm;
        nearestWait = wait;
      }
    }
    return tonight;
  }

  Widget _tonightCard(SleepAlarm alarm, AppLocalizations l10n, double width) {
    final duration = alarm.durationMinutes;
    final rounded = ((duration * 100) / _idealSleepMinutes).round();
    final percentage = rounded > 100 ? 100 : rounded;
    return Container(
      width: double.maxFinite,
      margin: const EdgeInsets.symmetric(
        vertical: 10,
        horizontal: 20,
      ),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColor.primaryColor7.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.sleepTonightDuration(duration ~/ 60, duration % 60),
            style: TextStyle(
              color: AppColor.black,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              fontFamily: AppStrings.fontFamilyBody,
            ),
          ),
          const SizedBox(height: 15),
          Stack(
            alignment: Alignment.center,
            children: [
              SimpleAnimationProgressBar(
                height: 15,
                width: width - 80,
                backgroundColor: AppColor.lightGray,
                foregroundColor: AppColor.primaryColor1,
                ratio: percentage / 100,
                direction: Axis.horizontal,
                curve: Curves.fastLinearToSlowEaseIn,
                duration: const Duration(seconds: 3),
                borderRadius: BorderRadius.circular(7.5),
                gradientColor: LinearGradient(
                  colors: AppColor.primaryG8,
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              Text(
                '$percentage%',
                style: TextStyle(
                  color: AppColor.onPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppStrings.fontFamilyBody,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _alarmCard(SleepAlarm alarm, AppLocalizations l10n) {
    final bool isSmallScreen = Responsive.of(context).isCompact;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: AppColor.shadow, blurRadius: 2)],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              "assets/images/bed.png",
              width: 40,
              height: 40,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${l10n.bedtime} ${alarm.bedTimeLabel}",
                  style: TextStyle(
                    color: AppColor.black,
                    fontSize: isSmallScreen ? 12 : 14,
                    fontWeight: FontWeight.w600,
                    fontFamily: AppStrings.fontFamilyBody,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "${l10n.wakeUp} ${alarm.wakeTimeLabel} | ${alarm.daysLabel}",
                  style: TextStyle(
                    color: AppColor.gray,
                    fontSize: isSmallScreen ? 10 : 12,
                    fontWeight: FontWeight.w500,
                    fontFamily: AppStrings.fontFamilyBody,
                  ),
                ),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Transform.scale(
                scale: isSmallScreen ? 0.7 : 0.8,
                child: Semantics(
                  label: l10n.sleepAlarmEnabled,
                  child: Switch(
                    value: alarm.enabled,
                    onChanged: (value) => _toggleAlarm(alarm, value),
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.sleepDeleteAlarm,
                onPressed: () => _deleteAlarm(alarm),
                icon: const Icon(Icons.delete_outline, size: 20),
                color: AppColor.gray,
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    var media = MediaQuery.of(context).size;
    final tonightAlarm = _tonightAlarm(_alarms, DateTime.now());
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        centerTitle: true,
        elevation: 0,
        leading: Semantics(
          button: true,
          label: l10n.back,
          child: ExcludeSemantics(
            child: InkWell(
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
          ),
        ),
        title: Text(
          l10n.sleepSchedule,
          style: TextStyle(
            color: AppColor.black,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            fontFamily: AppStrings.fontFamilyBody,
          ),
        ),
        actions: [
          Semantics(
            button: true,
            label: l10n.sleepMoreOptions,
            child: ExcludeSemantics(
              child: InkWell(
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
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 20,
                  ),
                  child: Container(
                    width: double.maxFinite,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColor.primaryColor4.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    // No fixed height: the copy wraps at large text scales and
                    // the card grows with it instead of clipping.
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 15),
                              Text(
                                l10n.sleepIdealHours,
                                style: TextStyle(
                                  color: AppColor.black,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: AppStrings.fontFamilyPoppins,
                                ),
                              ),
                              Text(
                                l10n.sleepDuration(8, 30),
                                style: TextStyle(
                                  color: AppColor.primaryColor2,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: AppStrings.fontFamilyBody,
                                ),
                              ),
                              const SizedBox(height: 12),
                              NormalButton(
                                textColor: AppColor.primaryText,
                                text: l10n.sleepLearnMore,
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const LearnMoreSleep(),
                                    ),
                                  );
                                },
                                backgroundColor: AppColor.white,
                                widthSize: 95,
                                heightSize: 35,
                                borderColor: AppColor.primaryText,
                                fontSize: 14,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Image.asset(
                          AppAssets.sleepImage,
                          width: media.width * 0.25,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: media.width * 0.05),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 20,
                  ),
                  child: Text(
                    l10n.sleepYourSchedule,
                    style: TextStyle(
                      color: AppColor.black,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFamily: AppStrings.fontFamilyPoppins,
                    ),
                  ),
                ),
                WeekDateStrip(
                  selectedDate: _selectedDateAppBBar,
                  onDateSelected: (date) => setState(() {
                    _selectedDateAppBBar = date;
                  }),
                ),
                SizedBox(height: media.width * 0.03),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 24,
                    ),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_alarms.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 24,
                    ),
                    child: Center(
                      child: Text(
                        l10n.noSleepAlarms,
                        style: TextStyle(
                          color: AppColor.gray,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          fontFamily: AppStrings.fontFamilyBody,
                        ),
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        for (final alarm in _alarms) _alarmCard(alarm, l10n),
                      ],
                    ),
                  ),
                if (tonightAlarm != null)
                  _tonightCard(tonightAlarm, l10n, media.width),
              ],
            ),
            SizedBox(height: media.width * 0.17),
          ],
        ),
      ),
      floatingActionButton: Semantics(
        button: true,
        label: l10n.sleepAddAlarmSemantics,
        child: ExcludeSemantics(
          child: InkResponse(
            onTap: _openAddAlarm,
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
