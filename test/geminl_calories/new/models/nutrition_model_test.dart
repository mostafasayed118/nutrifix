import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/geminl_calories/new/models/nutrition_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromMap strips markdown and normalizes spacing', () {
    final model = NutritionModelNew.fromMap(<String, dynamic>{
      'title': 'Oatmeal',
      'description': '  # Oats  **290 kcal**\n\n  Protein  10g  ',
      'sugar': '5 g',
      'protein': '10 g',
      'fibers': '4 g',
      'fats': '6 g',
    });

    expect(model.title, 'Oatmeal');
    expect(model.description, 'Oats 290 kcal\n\nProtein 10g');
    expect(model.sugar, '5 g');
    expect(model.protein, '10 g');
    expect(model.fibers, '4 g');
    expect(model.fats, '6 g');
  });

  test('fromMap falls back to the localized title when it is missing', () {
    final model = NutritionModelNew.fromMap(<String, dynamic>{
      'description': '100 kcal',
    });

    expect(model.title, AppStrings.aiNutritionInformationTitle);
    expect(model.sugar, isEmpty);
    expect(model.protein, isEmpty);
    expect(model.fibers, isEmpty);
    expect(model.fats, isEmpty);
  });
}
