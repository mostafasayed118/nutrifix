import 'package:nutrifix/view/meal_planner/models/meal_schedule_entry.dart';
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

    test('detail fields round-trip and omit when absent', () {
      final entry = MealScheduleEntry(
        id: 9,
        date: DateTime(2026, 10, 21),
        mealType: 'Lunch',
        foodName: 'Salmon Nigiri',
        calories: 120,
        imagePath: 'assets/images/sushi.png',
        proteinGrams: 12,
        description: 'Fresh salmon over seasoned rice.',
      );

      final json = entry.toJson();
      expect(json['imagePath'], 'assets/images/sushi.png');
      expect(json['proteinGrams'], 12);
      expect(json['description'], isNotEmpty);

      final parsed = MealScheduleEntry.fromJson(json);
      expect(parsed.imagePath, 'assets/images/sushi.png');
      expect(parsed.proteinGrams, 12);
      expect(parsed.carbsGrams, isNull);
      expect(parsed.fatsGrams, isNull);
      expect(parsed.description, 'Fresh salmon over seasoned rice.');

      final bare = MealScheduleEntry.fromJson(<String, dynamic>{
        'id': 10,
        'date': '2026-10-21T00:00:00.000',
        'mealType': 'Dinner',
        'foodName': 'Soup',
        'proteinGrams': 'lots',
      });
      expect(bare.imagePath, isNull);
      expect(bare.proteinGrams, isNull);

      final bareJson = MealScheduleEntry(
        id: 11,
        date: DateTime(2026, 10, 21),
        mealType: 'Dinner',
        foodName: 'Soup',
      ).toJson();
      expect(bareJson.containsKey('imagePath'), isFalse);
      expect(bareJson.containsKey('proteinGrams'), isFalse);
      expect(bareJson.containsKey('carbsGrams'), isFalse);
      expect(bareJson.containsKey('fatsGrams'), isFalse);
      expect(bareJson.containsKey('description'), isFalse);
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
