import 'package:fitness_workout_app_1/core/utils/app_strings.dart';

class NutritionModelNew {
  final String title;
  final String description;
  final String sugar;
  final String protein;
  final String fibers;
  final String fats;

  NutritionModelNew({
    this.title = '',
    this.description = '',
    this.sugar = '',
    this.protein = '',
    this.fibers = '',
    this.fats = '',
  });

  factory NutritionModelNew.fromMap(Map<String, dynamic> map) {
    // Convert and clean the response from Gemini API
    var cleanedDescription = map['description']
        .replaceAll(RegExp(r'[\*#]'), '')
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r' *\n *'), '\n')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
    return NutritionModelNew(
      title: map['title'] ?? AppStrings.aiNutritionInformationTitle,
      description: cleanedDescription,
      sugar: map['sugar'] ?? '',
      protein: map['protein'] ?? '',
      fibers: map['fibers'] ?? '',
      fats: map['fats'] ?? '',
    );
  }
}
