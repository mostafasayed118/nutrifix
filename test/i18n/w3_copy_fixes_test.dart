import 'dart:convert';
import 'dart:io';

import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations_ar.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _enArb() =>
    jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  test('English copy fixes are in the generated localizations', () {
    final en = AppLocalizationsEn();

    expect(en.workoutDifficulty, 'Difficulty');
    expect(en.mealScheduleBreakfastTitle, 'Breakfast');
    expect(en.mealScheduleTitle, 'Meal Schedule');
    expect(en.whatYourGoalTitleThree, 'Lose Fat');
    expect(en.whatYourGoalSubTitleTwo, contains('add lean\n muscle'));
    expect(en.aiMealNoPlanGenerated, 'No meal plan generated');
    expect(en.aiWorkoutNoPlanGenerated, _enArb()['aiWorkoutNoPlanGenerated']);
    expect(en.aiWorkoutNoPlanGenerated, isNot(en.aiMealNoPlanGenerated));
    expect(en.aiWorkoutNoPlanGenerated, contains('workout'));

    expect(AppStrings.whatYourGoalTitleThree, 'Lose Fat');
    expect(AppStrings.whatYourGoalSubTitleTwo, contains('add lean\n muscle'));
  });

  test('Arabic values changed only where the same error existed', () {
    final ar = AppLocalizationsAr();

    expect(ar.mealScheduleTitle, 'جدول الوجبات');
    expect(ar.aiMealNoPlanGenerated, 'لم يتم إنشاء خطة وجبات');
    expect(ar.aiWorkoutNoPlanGenerated, 'لم يتم إنشاء خطة تمارين');

    expect(ar.workoutDifficulty, 'مستوى الصعوبة');
    expect(ar.mealScheduleBreakfastTitle, 'الإفطار');
    expect(ar.whatYourGoalTitleThree, 'حرق الدهون');
  });
}
