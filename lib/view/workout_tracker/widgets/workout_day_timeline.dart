import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/common/common.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/widgets/workout_schedule_empty_state.dart';

/// 24-hour timeline of the entries scheduled for the selected day.
class WorkoutDayTimeline extends StatelessWidget {
  const WorkoutDayTimeline({
    super.key,
    required this.entries,
    required this.width,
    required this.onAddSchedule,
    required this.onEntryTap,
    required this.timeLabel,
  });

  final List<WorkoutScheduleEntry> entries;
  final double width;
  final VoidCallback onAddSchedule;
  final void Function(WorkoutScheduleEntry entry) onEntryTap;
  final String Function(WorkoutScheduleEntry entry) timeLabel;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return WorkoutScheduleEmptyState(onAddSchedule: onAddSchedule);
    }
    return SizedBox(
      width: width,
      child: ListView.separated(
        shrinkWrap: true,
        itemBuilder: (context, index) {
          var availWidth = (width - (80 + 40)).clamp(80.0, 520.0);
          var slotArr = entries.where((entry) {
            return entry.hour == index;
          }).toList();

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            height: 48,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(
                  width: 80,
                  child: Text(
                    getTime(index * 60),
                    style: TextStyle(
                      color: context.appColors.black,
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
                              onEntryTap(entry);
                            },
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 6.5),
                              child: Container(
                                height: 35,
                                width: availWidth * 0.6,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                alignment: Alignment.centerLeft,
                                decoration: BoxDecoration(
                                  color: context.appColors.white,
                                  borderRadius: BorderRadius.circular(17.5),
                                  border: Border.all(
                                    color: context.appColors.primaryText,
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        "${entry.title}, ${timeLabel(entry)}",
                                        maxLines: 1,
                                        style: TextStyle(
                                          color: context.appColors.primaryText,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          fontFamily:
                                              AppConstants.fontFamilyPoppins,
                                        ),
                                      ),
                                    ),
                                    if (entry.done)
                                      Icon(
                                        Icons.check_circle,
                                        size: 16,
                                        color: context.appColors.primaryText,
                                      ),
                                  ],
                                ),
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
            color: context.appColors.divider,
            height: 1,
          );
        },
        itemCount: 24,
      ),
    );
  }
}
