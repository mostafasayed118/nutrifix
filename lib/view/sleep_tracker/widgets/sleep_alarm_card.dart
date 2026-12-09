import 'package:flutter/material.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/sleep_tracker/models/sleep_alarm.dart';

/// One stored alarm with its enable switch, edit and delete actions.
class SleepAlarmCard extends StatelessWidget {
  const SleepAlarmCard({
    super.key,
    required this.alarm,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final SleepAlarm alarm;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bool isSmallScreen = Responsive.of(context).isCompact;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      decoration: BoxDecoration(
        color: context.appColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: context.appColors.shadow, blurRadius: 2)],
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
                    color: context.appColors.black,
                    fontSize: isSmallScreen ? 12 : 14,
                    fontWeight: FontWeight.w600,
                    fontFamily: AppConstants.fontFamilyBody,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "${l10n.wakeUp} ${alarm.wakeTimeLabel} | ${alarm.daysLabel}",
                  style: TextStyle(
                    color: context.appColors.gray,
                    fontSize: isSmallScreen ? 10 : 12,
                    fontWeight: FontWeight.w500,
                    fontFamily: AppConstants.fontFamilyBody,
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
                    onChanged: onToggle,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.profileEditButton,
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 20),
                color: context.appColors.gray,
              ),
              IconButton(
                tooltip: l10n.sleepDeleteAlarm,
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, size: 20),
                color: context.appColors.gray,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
