import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/home/latest_workout_rows.dart';
import 'package:nutrifix/view/workout_tracker/workout_detail_view.dart';
import 'package:nutrifix/widget/workout_row.dart';

class LatestWorkoutSection extends StatelessWidget {
  const LatestWorkoutSection({
    super.key,
    required this.items,
    required this.contentWidth,
  });

  final List<LatestWorkoutItem> items;
  final double contentWidth;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.latestWorkout,
              style: TextStyle(
                color: AppColor.black,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                fontFamily: AppStrings.fontFamilyPoppins,
              ),
            ),
          ],
        ),
        SizedBox(height: contentWidth * 0.05),
        ListView.builder(
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            final entry = item.entry;
            return InkWell(
              onTap: () {
                if (!entry.done) {
                  // Not finished yet: open the workout itself. The
                  // congratulations screen is only for completed entries.
                  final l10n = AppLocalizations.of(context);
                  final now = DateTime.now();
                  final day = DateUtils.isSameDay(entry.date, now)
                      ? l10n.workoutToday
                      : DateUtils.isSameDay(
                          entry.date,
                          now.add(const Duration(days: 1)),
                        )
                          ? l10n.workoutTomorrow
                          : DateFormat.E(
                              Localizations.localeOf(context).toLanguageTag(),
                            ).format(entry.date);
                  final time = DateFormat('h:mm a').format(
                    DateTime(
                      entry.date.year,
                      entry.date.month,
                      entry.date.day,
                      entry.hour,
                      entry.minute,
                    ),
                  );
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) => WorkoutDetailView(
                        dObj: <String, dynamic>{
                          'id': entry.id,
                          'image': 'assets/images/Workout_Pic.png',
                          'title': entry.title,
                          'exercises': day,
                          'time': time,
                          'schedule': '$day, $time',
                          if (entry.durationMinutes != null)
                            'duration': entry.durationMinutes,
                          if (entry.caloriesKcal != null)
                            'calories': entry.caloriesKcal,
                          if (entry.exercises.isNotEmpty)
                            'exerciseList':
                                entry.exercises.map((e) => e.toJson()).toList(),
                          if (entry.equipment.isNotEmpty)
                            'equipment': entry.equipment,
                          if (entry.difficulty != null)
                            'difficulty': entry.difficulty,
                        },
                      ),
                    ),
                  );
                  return;
                }
                AppRoutes.navigate(
                  context,
                  AppRoutes.finishedWorkout,
                  arguments: entry,
                );
              },
              child: WorkoutRow(entry: entry, image: item.image),
            );
          },
        ),
      ],
    );
  }
}
