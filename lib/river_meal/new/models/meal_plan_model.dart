import 'package:fitness_workout_app_1/core/ai/plan_document.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';

export 'package:fitness_workout_app_1/core/ai/plan_document.dart'
    show InvalidPlanResponseException;

class MealPlan {
  static const int maxResponseLength = 20000;

  final String title;
  final String subtitle;
  final String description;

  MealPlan({
    required this.title,
    required this.subtitle,
    required this.description,
  });

  factory MealPlan.fromApiResponse(String response) {
    final document = parsePlanDocument(
      response,
      fallbackTitle: AppStrings.aiMealGeneratedTitle,
      maxResponseLength: maxResponseLength,
    );
    return MealPlan(
      title: document.title,
      subtitle: AppStrings.aiMealGeneratedSubtitle,
      description: document.description,
    );
  }

  static MealPlan? fromStoredMap(Object? value) {
    if (value is! Map) return null;
    final title = value['title'];
    final description = value['description'];
    if (title is! String ||
        description is! String ||
        title.trim().isEmpty ||
        description.trim().isEmpty) {
      return null;
    }
    return MealPlan(
      title: title,
      subtitle: AppStrings.aiMealGeneratedSubtitle,
      description: description,
    );
  }
}
