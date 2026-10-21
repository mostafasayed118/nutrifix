import 'package:fitness_workout_app_1/geminl_calories/new/services/nutrition_ai_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late NutritionAiService service;

  setUp(() {
    service = NutritionAiService();
  });

  test('extractNutritionValue parses values from a multi-line response', () {
    const response = 'Sugar: 12 g\n'
        'Protein: 3.5 g\n'
        'Fibers: 2g\n'
        'Fats: 8 g';

    expect(service.extractNutritionValue(response, 'Sugar'), '12 g');
    expect(service.extractNutritionValue(response, 'Protein'), '3.5 g');
    expect(service.extractNutritionValue(response, 'Fibers'), '2g');
    expect(service.extractNutritionValue(response, 'Fats'), '8 g');
  });

  test('extractNutritionValue is case-insensitive', () {
    expect(service.extractNutritionValue('sugar: 9 g', 'Sugar'), '9 g');
  });

  test('extractNutritionValue returns empty when the nutrient is missing', () {
    expect(service.extractNutritionValue('Sugar: 12 g', 'Protein'), '');
  });

  test('extractNutritionValue does not match Fats when only Fat is present',
      () {
    expect(service.extractNutritionValue('Fat: 5 g', 'Fats'), '');
  });
}
