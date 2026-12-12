import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/sleep_tracker/models/sleep_alarm.dart';
import 'package:nutrifix/view/sleep_tracker/widgets/sleep_alarm_card.dart';

/// Loading, empty and populated alarm list of the selected day.
class SleepAlarmList extends StatelessWidget {
  const SleepAlarmList({
    super.key,
    required this.loading,
    required this.alarms,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final bool loading;
  final List<SleepAlarm> alarms;
  final void Function(SleepAlarm alarm, bool enabled) onToggle;
  final void Function(SleepAlarm alarm) onEdit;
  final void Function(SleepAlarm alarm) onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 24,
        ),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (alarms.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 24,
        ),
        child: Center(
          child: Text(
            l10n.noSleepAlarms,
            style: TextStyle(
              color: context.appColors.gray,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              fontFamily: AppConstants.fontFamilyBody,
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          for (final alarm in alarms)
            SleepAlarmCard(
              alarm: alarm,
              onToggle: (value) => onToggle(alarm, value),
              onEdit: () => onEdit(alarm),
              onDelete: () => onDelete(alarm),
            ),
        ],
      ),
    );
  }
}
