// Model for meal plans
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';

class MealPlan {
  final String title;
  final String subtitle;
  final String description;

  MealPlan({
    required this.title,
    required this.subtitle,
    required this.description,
  });

  // Factory method to create a MealPlan from API response
  factory MealPlan.fromApiResponse(String response) {
    // Clean up the response text
    final cleanedText = response.replaceAll(RegExp(r'[\*\#]'), '');
    // Logic to parse the cleanedText and create a MealPlan object
    return MealPlan(
      title: AppStrings.aiMealGeneratedTitle,
      subtitle: AppStrings.aiMealGeneratedSubtitle,
      description: cleanedText,
    );
  }
}
