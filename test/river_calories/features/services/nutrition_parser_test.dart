import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/services/river_ai_service.dart';
import 'package:nutrifix/river_calories/features/services/nutrition_ai_service.dart';

void main() {
  late NutritionAiService service;

  setUp(() {
    service = NutritionAiService(RiverAiService());
  });

  test('parseNutritionResponse parses title, body and macros', () {
    final parsed = service.parseNutritionResponse(
      'Title: Oatmeal\n'
      'Description: A warm bowl with berries.\n'
      'Sugar: 5 g\n'
      'Protein: 10 g\n'
      'Fibers: 4 g\n'
      'Fats: 6 g',
    );

    expect(parsed['title'], 'Oatmeal');
    expect(parsed['description'], 'A warm bowl with berries.');
    expect(parsed['sugar'], '5 g');
    expect(parsed['protein'], '10 g');
    expect(parsed['fibers'], '4 g');
    expect(parsed['fats'], '6 g');
  });

  test('parseNutritionResponse strips scaffolding from a markdown reply', () {
    final parsed = service.parseNutritionResponse(
      '# Title: **Oats**\nDescription: 290 kcal\nSugar: 5 g',
    );

    expect(parsed['title'], 'Oats');
    expect(parsed['description'], '290 kcal');
  });

  test('parseNutritionResponse keeps the description empty when absent', () {
    final parsed = service.parseNutritionResponse('Sugar: 5 g\nProtein: 10 g');

    expect(parsed['description'], isEmpty);
    expect(parsed['sugar'], '5 g');
    expect(parsed['protein'], '10 g');
  });

  test('parseNutritionResponse rejects empty and oversized replies', () {
    expect(
      () => service.parseNutritionResponse('   \n  '),
      throwsException,
    );
    expect(
      () => service.parseNutritionResponse('x' * 20001),
      throwsException,
    );
  });
}
