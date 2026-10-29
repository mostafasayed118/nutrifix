import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/river_meal/new/models/meal_plan_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromApiResponse strips markdown markers and keeps the text', () {
    final plan = MealPlan.fromApiResponse(
      '*Breakfast*\n# Oats\n- 200 ml milk',
    );

    expect(plan.description, 'Breakfast\n Oats\n- 200 ml milk');
    expect(plan.title, 'Breakfast');
  });

  test('fromApiResponse uses an explicit Title line and drops its scaffolding',
      () {
    final plan = MealPlan.fromApiResponse(
      'Title: Lean Cut\nDescription: Day 1: oats and eggs.',
    );

    expect(plan.title, 'Lean Cut');
    expect(plan.description, 'Day 1: oats and eggs.');
    expect(plan.subtitle, 'Based on your input');
  });

  test('fromApiResponse rejects an empty reply', () {
    expect(
      () => MealPlan.fromApiResponse('   \n  '),
      throwsA(isA<InvalidPlanResponseException>()),
    );
  });

  test('fromApiResponse rejects an oversized reply', () {
    expect(
      () => MealPlan.fromApiResponse('x' * 20001),
      throwsA(isA<InvalidPlanResponseException>()),
    );
  });

  test('fromApiResponse rejects a refusal instead of storing it', () {
    expect(
      () => MealPlan.fromApiResponse("I'm sorry, I can't help with that."),
      throwsA(isA<InvalidPlanResponseException>()),
    );
  });

  test('fromStoredMap only accepts complete string maps', () {
    final plan = MealPlan.fromStoredMap(<Object?, Object?>{
      'title': 'One',
      'subtitle': 'S1',
      'description': 'D1',
    });

    expect(plan, isNotNull);
    expect(plan!.title, 'One');
    expect(plan.subtitle, AppStrings.aiMealGeneratedSubtitle);
    expect(plan.description, 'D1');
    expect(MealPlan.fromStoredMap('not a map'), isNull);
    expect(MealPlan.fromStoredMap(<Object?, Object?>{'title': 'One'}), isNull);
  });
}
