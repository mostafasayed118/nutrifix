import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/sleep_tracker/providers/sleep_alarm_provider.dart';
import 'package:nutrifix/widget/normal_button.dart';
import 'package:nutrifix/widget/today_sleep_schedule_row.dart';

class SleepTrackerView extends ConsumerStatefulWidget {
  const SleepTrackerView({super.key});

  @override
  ConsumerState<SleepTrackerView> createState() => _SleepTrackerViewState();
}

class _SleepTrackerViewState extends ConsumerState<SleepTrackerView> {
  List<TodaySleepScheduleData> todaySleepArr = [];
  bool _loadingSchedule = true;
  AppLocalizations? _l10n;

  @override
  void initState() {
    super.initState();
    _loadTodaySchedule();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _l10n = AppLocalizations.of(context);
  }

  Future<void> _loadTodaySchedule() async {
    final repository = ref.read(sleepAlarmProvider);
    await repository.load();
    if (!mounted) {
      return;
    }
    final today = DateTime.now();
    final entries = <TodaySleepScheduleData>[];
    for (final alarm in repository.alarms) {
      // "Today" means enabled alarms scheduled for today's weekday; an
      // empty day list means every day.
      if (!alarm.enabled) {
        continue;
      }
      if (alarm.days.isNotEmpty && !alarm.days.contains(today.weekday)) {
        continue;
      }
      entries.add(
        TodaySleepScheduleData(
          name: _l10n?.bedtime ?? AppLocalizations.of(context).bedtime,
          image: 'assets/images/bed.png',
          time: _alarmDateTime(today, alarm.bedHour, alarm.bedMinute),
          duration: alarm.durationLabel,
        ),
      );
      entries.add(
        TodaySleepScheduleData(
          name: _l10n?.sleepAlarm ?? AppLocalizations.of(context).sleepAlarm,
          image: 'assets/images/alarm.png',
          time: _alarmDateTime(today, alarm.wakeHour, alarm.wakeMinute),
          duration: alarm.daysLabel,
        ),
      );
    }
    setState(() {
      todaySleepArr = entries;
      _loadingSchedule = false;
    });
  }

  String _alarmDateTime(DateTime date, int hour, int minute) {
    return DateFormat('dd/MM/yyyy hh:mm aa').format(
      DateTime(date.year, date.month, date.day, hour, minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: context.appBar(
        leading: appBarBackButton(
          onTap: () {
            Navigator.pop(context);
          },
        ),
        title: context.appBarTitle(l10n.sleepTracker),
        actions: [
          appBarMoreButton(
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
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.maxFinite,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      // G4 ends on a pale blue, which drops the white copy below
                      // AA in light mode; G1 keeps both stops dark.
                      gradient:
                          LinearGradient(colors: context.appColors.primaryG1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              l10n.sleepLastNight,
                              style: TextStyle(
                                color: context.appColors.onPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                fontFamily: AppConstants.fontFamilyKhand,
                              ),
                            ),
                            SizedBox(width: media.width * 0.05),
                            Image.asset("assets/images/stars.png", width: 30),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.sleepNoData,
                          style: TextStyle(
                            color: context.appColors.onPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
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
                      color: context.appColors.primaryColor4
                          .withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.sleepDailySchedule,
                          style: TextStyle(
                            color: context.appColors.black,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(
                          width: 70,
                          height: 48,
                          child: NormalButton(
                            textColor: context.appColors.primaryText,
                            text: l10n.check,
                            onPressed: () {
                              AppRoutes.navigate(
                                  context, AppRoutes.sleepSchedule);
                            },
                            backgroundColor: context.appColors.white,
                            widthSize: 68,
                            heightSize: 48,
                            borderColor: context.appColors.primaryText,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: media.width * 0.05),
                  Text(
                    l10n.sleepTodaySchedule,
                    style: TextStyle(
                      color: context.appColors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      fontFamily: AppConstants.fontFamilyPoppins,
                    ),
                  ),
                  SizedBox(height: media.width * 0.03),
                  if (_loadingSchedule)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (todaySleepArr.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        l10n.noSleepAlarms,
                        style: TextStyle(
                          color: context.appColors.gray,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      padding: EdgeInsets.zero,
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: todaySleepArr.length,
                      itemBuilder: (context, index) {
                        return TodaySleepScheduleRow(
                          sObj: todaySleepArr[index],
                        );
                      },
                    ),
                ],
              ),
            ),
            SizedBox(height: media.width * 0.05),
          ],
        ),
      ),
    );
  }
}
