import 'package:fitness_workout_app_1/view/meal_planner/models/meal_schedule_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MealScheduleEntry', () {
    test('toJson/fromJson round-trips every field', () {
      final entry = MealScheduleEntry(
        id: 7,
        date: DateTime(2026, 10, 21),
        mealType: 'Breakfast',
        foodName: 'Blueberry Pancake',
        calories: 230,
        done: true,
      );

      final parsed = MealScheduleEntry.fromJson(entry.toJson());

      expect(parsed.id, 7);
      expect(parsed.date, DateTime(2026, 10, 21));
      expect(parsed.mealType, 'Breakfast');
      expect(parsed.foodName, 'Blueberry Pancake');
      expect(parsed.calories, 230);
      expect(parsed.done, isTrue);
    });

    test('copyWith(done) changes only the done flag', () {
      final entry = MealScheduleEntry(
        id: 3,
        date: DateTime(2026, 10, 21),
        mealType: 'Lunch',
        foodName: 'Salmon Nigiri',
        calories: 120,
      );

      final completed = entry.copyWith(done: true);

      expect(completed.done, isTrue);
      expect(completed.id, 3);
      expect(completed.date, DateTime(2026, 10, 21));
      expect(completed.mealType, 'Lunch');
      expect(completed.foodName, 'Salmon Nigiri');
      expect(completed.calories, 120);
      expect(entry.done, isFalse);
    });
  });
}
