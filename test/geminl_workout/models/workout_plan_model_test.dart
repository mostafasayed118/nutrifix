import 'package:fitness_workout_app_1/geminl_workout/models/workout_plan_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromApiResponse strips markdown markers and keeps the text', () {
    final plan = WorkoutPlan.fromApiResponse(
      '*Day 1*\n# Warm up\n- Squats 3x10',
    );

    expect(plan.description, 'Day 1\n Warm up\n- Squats 3x10');
  });

  test('fromApiResponse sets the fixed title and subtitle', () {
    final plan = WorkoutPlan.fromApiResponse('anything');

    expect(plan.title, 'Generated Workout Plan');
    expect(plan.subtitle, 'Based on your input');
  });

  test('fromApiResponse keeps plain text unchanged', () {
    final plan = WorkoutPlan.fromApiResponse('Rest day');

    expect(plan.description, 'Rest day');
  });
}
