import 'package:flutter/material.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/widget/normal_button.dart';

class FinishedWorkoutView extends StatelessWidget {
  const FinishedWorkoutView({super.key, this.entry});

  /// The workout the user just finished, when the caller has it.
  final WorkoutScheduleEntry? entry;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context).size;
    final l10n = AppLocalizations.of(context);
    final workout = entry;
    final calories = workout?.caloriesKcal;
    // "kCal" is a standard symbol: identical in EN and AR, never translated.
    final kcalText = calories == null ? '--' : '$calories kCal';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          // The content scrolls on short screens / large text scales; the
          // button stays pinned to the bottom as before.
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 95),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 20),
                    Image.asset(
                      AppAssets.finishedImage,
                      height: media.width * 0.8,
                      fit: BoxFit.fitHeight,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      AppStrings.congratulations,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColor.primaryText,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        fontFamily: AppStrings.fontFamilyPoppins,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      AppStrings.quotation,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColor.primaryColor4,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        fontFamily: AppStrings.fontFamilyBody,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "-Jack Lalanne",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColor.primaryColor4,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFamily: AppStrings.fontFamilyBody,
                      ),
                    ),
                    if (workout != null) ...[
                      const SizedBox(height: 20),
                      Text(
                        '$kcalText | '
                        '${l10n.workoutRowDurationMinutes(workout.durationMinutes?.toString() ?? '--')}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColor.gray,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          fontFamily: AppStrings.fontFamilyBody,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 15,
                child: NormalButton(
                  textColor: AppColor.primaryText,
                  text: AppStrings.backToHome,
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  backgroundColor: AppColor.white,
                  widthSize: 315,
                  heightSize: 60,
                  borderColor: AppColor.primaryText,
                  fontSize: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
