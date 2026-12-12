import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/widget/normal_button.dart';

/// Detail dialog for one scheduled workout.
class WorkoutEntryDialog extends StatelessWidget {
  const WorkoutEntryDialog({
    super.key,
    required this.entry,
    required this.dayLabel,
    required this.timeLabel,
    required this.onClose,
    required this.onMarkDone,
    required this.onEdit,
    required this.onDelete,
  });

  final WorkoutScheduleEntry entry;
  final String dayLabel;
  final String timeLabel;
  final VoidCallback onClose;
  final VoidCallback onMarkDone;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      backgroundColor: Colors.transparent,
      contentPadding: EdgeInsets.zero,
      content: Container(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        decoration: BoxDecoration(
          color: context.appColors.white,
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
                      onTap: onClose,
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
                  AppLocalizations.of(context).workoutSchedule,
                  style: TextStyle(
                    color: context.appColors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    fontFamily: AppConstants.fontFamilyPoppins,
                  ),
                ),
                Semantics(
                  button: true,
                  label: l10n.profileEditButton,
                  child: ExcludeSemantics(
                    child: InkWell(
                      onTap: onEdit,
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
                          color: context.appColors.gray,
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
                      onTap: onDelete,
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
                          color: context.appColors.gray,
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
                color: context.appColors.black,
                fontSize: 16,
                fontWeight: FontWeight.w500,
                fontFamily: AppConstants.fontFamilyPoppins,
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
                  "$dayLabel | $timeLabel",
                  style: TextStyle(
                    color: context.appColors.gray,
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
                    color: context.appColors.primaryText,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    AppLocalizations.of(context).done,
                    style: TextStyle(
                      color: context.appColors.primaryText,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 15),
            NormalButton(
              textColor: context.appColors.primaryText,
              text: entry.done
                  ? AppLocalizations.of(context).done
                  : AppLocalizations.of(context).markAsDone,
              onPressed: onMarkDone,
              backgroundColor: context.appColors.white,
              widthSize: 200,
              heightSize: 50,
              borderColor: context.appColors.primaryText,
              fontSize: 20,
            ),
          ],
        ),
      ),
    );
  }
}
