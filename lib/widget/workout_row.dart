import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:simple_animation_progress_bar/simple_animation_progress_bar.dart';

class WorkoutRow extends StatelessWidget {
  final WorkoutScheduleEntry entry;
  final String image;
  const WorkoutRow({super.key, required this.entry, required this.image});

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    var isPortrait = media.height > media.width;
    final l10n = AppLocalizations.of(context);
    // "kCal" is a standard symbol: identical in EN and AR, never translated.
    final kcalText =
        entry.caloriesKcal == null ? '--' : '${entry.caloriesKcal} kCal';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
      decoration: BoxDecoration(
        color: context.appColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: context.appColors.shadow, blurRadius: 2)],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              image,
              width: isPortrait ? 60 : 80,
              height: isPortrait ? 60 : 80,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: TextStyle(
                    color: context.appColors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    fontFamily: AppConstants.fontFamilyPoppins,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$kcalText | '
                  '${l10n.workoutRowDurationMinutes(entry.durationMinutes?.toString() ?? '--')}',
                  style: TextStyle(
                    color: context.appColors.gray,
                    fontSize: 12,
                    fontFamily: AppConstants.fontFamilyBody,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                SimpleAnimationProgressBar(
                  height: 15,
                  width: media.width * 0.5,
                  backgroundColor: context.appColors.lightGray,
                  foregroundColor: context.appColors.primaryColor1,
                  ratio: entry.done ? 1.0 : 0.0,
                  direction: Axis.horizontal,
                  curve: Curves.fastLinearToSlowEaseIn,
                  duration: const Duration(seconds: 5),
                  borderRadius: BorderRadius.circular(7.5),
                  gradientColor: LinearGradient(
                    colors: context.appColors.primaryG5,
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
