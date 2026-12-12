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
import 'package:nutrifix/view/sleep_tracker/sleep_add_alarm_view.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_alarm_scheduler.dart';
import 'package:nutrifix/view/sleep_tracker/widgets/sleep_alarm_list.dart';
import 'package:nutrifix/view/sleep_tracker/widgets/sleep_ideal_hours_card.dart';
import 'package:nutrifix/view/sleep_tracker/widgets/sleep_tonight_card.dart';
import 'package:nutrifix/widget/week_date_strip.dart';

class SleepScheduleView extends ConsumerStatefulWidget {
  const SleepScheduleView({super.key});

  @override
  ConsumerState<SleepScheduleView> createState() => _SleepScheduleViewState();
}

class _SleepScheduleViewState extends ConsumerState<SleepScheduleView> {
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
    final repository = ref.read(sleepAlarmProvider);
    await repository.load();
    if (!mounted) {
      return;
    }
    setState(() {
      _alarms = repository.alarms;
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
    setState(() => _alarms = ref.read(sleepAlarmProvider).alarms);
  }

  Future<void> _openEditAlarm(SleepAlarm alarm) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            SleepAddAlarmView(date: _selectedDateAppBBar, alarm: alarm),
      ),
    );
    if (!mounted) {
      return;
    }
    setState(() => _alarms = ref.read(sleepAlarmProvider).alarms);
  }

  Future<void> _toggleAlarm(SleepAlarm alarm, bool enabled) async {
    final updated = alarm.copyWith(enabled: enabled);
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
    if (!mounted) {
      return;
    }
    setState(() => _alarms = ref.read(sleepAlarmProvider).alarms);
    try {
      if (enabled) {
        await SleepAlarmScheduler.schedule(
          updated,
          mounted ? AppLocalizations.of(context) : null,
        );
      } else {
        await SleepAlarmScheduler.cancel(updated);
      }
    } catch (error) {
      try {
        await ref.read(sleepAlarmProvider).update(alarm);
      } catch (rollbackError) {
        AppLogger.error(
          '_SleepScheduleViewState._toggleAlarm rollback',
          rollbackError,
        );
      }
      if (!mounted) {
        return;
      }
      setState(() => _alarms = ref.read(sleepAlarmProvider).alarms);
      final l10n = AppLocalizations.of(context);
      showAppMessage(
        error is LocalTimeZoneUnavailableException
            ? l10n.notificationTimeZoneUnavailable
            : l10n.sleepCouldNotUpdateAlarm,
        success: false,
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
      showAppMessage(
        AppLocalizations.of(context).sleepCouldNotUpdateAlarm,
        success: false,
      );
      return;
    }
    try {
      await ref.read(sleepAlarmProvider).remove(alarm.id);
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
    if (!mounted) {
      return;
    }
    setState(() => _alarms = ref.read(sleepAlarmProvider).alarms);
  }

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    var media = MediaQuery.of(context).size;
    final tonightAlarm = _tonightAlarm(_alarms, DateTime.now());
    return Scaffold(
      appBar: context.appBar(
        leading: appBarBackButton(
          semanticLabel: l10n.back,
          onTap: () {
            Navigator.pop(context);
          },
        ),
        title: context.appBarTitle(
          l10n.sleepSchedule,
          fontSize: 16,
          fontFamily: AppConstants.fontFamilyBody,
        ),
        actions: [
          appBarMoreButton(
            semanticLabel: l10n.sleepMoreOptions,
            onTap: () {
              AppRoutes.navigateToSelectView(context);
            },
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
                SleepIdealHoursCard(width: media.width),
                SizedBox(height: media.width * 0.05),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 20,
                  ),
                  child: Text(
                    l10n.sleepYourSchedule,
                    style: TextStyle(
                      color: context.appColors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFamily: AppConstants.fontFamilyPoppins,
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
                SleepAlarmList(
                  loading: _loading,
                  alarms: _alarms
                      .where(
                        (alarm) =>
                            alarm.days.isEmpty ||
                            alarm.days.contains(_selectedDateAppBBar.weekday),
                      )
                      .toList(),
                  onToggle: _toggleAlarm,
                  onEdit: _openEditAlarm,
                  onDelete: _deleteAlarm,
                ),
                if (tonightAlarm != null)
                  SleepTonightCard(alarm: tonightAlarm, width: media.width),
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
