import 'package:fitness_workout_app_1/geminl_meal/new/models/meal_plan_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromApiResponse strips markdown markers and keeps the text', () {
    final plan = MealPlan.fromApiResponse(
      '*Breakfast*\n# Oats\n- 200 ml milk',
    );

    expect(plan.description, 'Breakfast\n Oats\n- 200 ml milk');
  });

  test('fromApiResponse sets the fixed title and subtitle', () {
    final plan = MealPlan.fromApiResponse('anything');

    expect(plan.title, 'Generated Meal Plan');
    expect(plan.subtitle, 'Based on your input');
  });

  test('fromApiResponse keeps plain text unchanged', () {
    final plan = MealPlan.fromApiResponse('Cheat day');

    expect(plan.description, 'Cheat day');
  });
}
