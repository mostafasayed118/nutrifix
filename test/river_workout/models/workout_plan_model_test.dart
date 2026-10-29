import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/river_workout/models/workout_plan_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromApiResponse strips markdown markers and keeps the text', () {
    final plan = WorkoutPlan.fromApiResponse(
      '*Day 1*\n# Warm up\n- Squats 3x10',
    );

    expect(plan.description, 'Day 1\n Warm up\n- Squats 3x10');
    expect(plan.title, 'Day 1');
  });

  test('fromApiResponse uses an explicit Title line and drops its scaffolding',
      () {
    final plan = WorkoutPlan.fromApiResponse(
      'Title: Push Pull\nDescription: Day 1: bench 3x10.',
    );

    expect(plan.title, 'Push Pull');
    expect(plan.description, 'Day 1: bench 3x10.');
    expect(plan.subtitle, 'Based on your input');
  });

  test('fromApiResponse rejects an empty reply', () {
    expect(
      () => WorkoutPlan.fromApiResponse('   \n  '),
      throwsA(isA<InvalidPlanResponseException>()),
    );
  });

  test('fromApiResponse rejects an oversized reply', () {
    expect(
      () => WorkoutPlan.fromApiResponse('x' * 20001),
      throwsA(isA<InvalidPlanResponseException>()),
    );
  });

  test('fromApiResponse rejects a refusal instead of storing it', () {
    expect(
      () => WorkoutPlan.fromApiResponse('As an AI I cannot create that plan.'),
      throwsA(isA<InvalidPlanResponseException>()),
    );
  });

  test('fromStoredMap only accepts complete string maps', () {
    final plan = WorkoutPlan.fromStoredMap(<Object?, Object?>{
      'title': 'One',
      'subtitle': 'S1',
      'description': 'D1',
    });

    expect(plan, isNotNull);
    expect(plan!.title, 'One');
    expect(plan.subtitle, AppStrings.aiWorkoutGeneratedSubtitle);
    expect(plan.description, 'D1');
    expect(WorkoutPlan.fromStoredMap('not a map'), isNull);
    expect(
        WorkoutPlan.fromStoredMap(<Object?, Object?>{'title': 'One'}), isNull);
  });
}
