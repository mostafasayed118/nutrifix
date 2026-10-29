import 'package:fitness_workout_app_1/core/ai/plan_document.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';

export 'package:fitness_workout_app_1/core/ai/plan_document.dart'
    show InvalidPlanResponseException;

class WorkoutPlan {
  static const int maxResponseLength = 20000;

  final String title;
  final String subtitle;
  final String description;

  WorkoutPlan({
    required this.title,
    required this.subtitle,
    required this.description,
  });

  factory WorkoutPlan.fromApiResponse(String response) {
    final document = parsePlanDocument(
      response,
      fallbackTitle: AppStrings.aiWorkoutGeneratedTitle,
      maxResponseLength: maxResponseLength,
    );
    return WorkoutPlan(
      title: document.title,
      subtitle: AppStrings.aiWorkoutGeneratedSubtitle,
      description: document.description,
    );
  }

  static WorkoutPlan? fromStoredMap(Object? value) {
    if (value is! Map) return null;
    final title = value['title'];
    final description = value['description'];
    if (title is! String ||
        description is! String ||
        title.trim().isEmpty ||
        description.trim().isEmpty) {
      return null;
    }
    return WorkoutPlan(
      title: title,
      subtitle: AppStrings.aiWorkoutGeneratedSubtitle,
      description: description,
    );
  }
}
