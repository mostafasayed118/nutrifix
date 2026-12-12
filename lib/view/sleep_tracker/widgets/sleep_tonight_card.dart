import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/sleep_tracker/models/sleep_alarm.dart';
import 'package:simple_animation_progress_bar/simple_animation_progress_bar.dart';

/// Tonight's expected sleep duration against the ideal night.
class SleepTonightCard extends StatelessWidget {
  const SleepTonightCard({
    super.key,
    required this.alarm,
    required this.width,
  });

  final SleepAlarm alarm;
  final double width;

  /// Ideal night used by the schedule header card (8 h 30 m).
  static const int _idealSleepMinutes = 8 * 60 + 30;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
        color: context.appColors.primaryColor7.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.sleepTonightDuration(duration ~/ 60, duration % 60),
            style: TextStyle(
              color: context.appColors.black,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              fontFamily: AppConstants.fontFamilyBody,
            ),
          ),
          const SizedBox(height: 15),
          Stack(
            alignment: Alignment.center,
            children: [
              SimpleAnimationProgressBar(
                height: 15,
                width: width - 80,
                backgroundColor: context.appColors.lightGray,
                foregroundColor: context.appColors.primaryColor1,
                ratio: percentage / 100,
                direction: Axis.horizontal,
                curve: Curves.fastLinearToSlowEaseIn,
                duration: const Duration(seconds: 3),
                borderRadius: BorderRadius.circular(7.5),
                gradientColor: LinearGradient(
                  colors: context.appColors.primaryG8,
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              Text(
                '$percentage%',
                style: TextStyle(
                  color: context.appColors.onPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppConstants.fontFamilyBody,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
