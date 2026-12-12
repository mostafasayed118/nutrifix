import 'package:nutrifix/core/ai/plan_document.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';

export 'package:nutrifix/core/ai/plan_document.dart'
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

  factory WorkoutPlan.fromApiResponse(String response,
      {AppLocalizations? l10n}) {
    final document = parsePlanDocument(
      response,
      fallbackTitle: (l10n ?? AppLocalizationsEn()).aiWorkoutGeneratedTitle,
      maxResponseLength: maxResponseLength,
    );
    return WorkoutPlan(
      title: document.title,
      subtitle: (l10n ?? AppLocalizationsEn()).aiWorkoutGeneratedSubtitle,
      description: document.description,
    );
  }

  static WorkoutPlan? fromStoredMap(Object? value, {AppLocalizations? l10n}) {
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
      subtitle: (l10n ?? AppLocalizationsEn()).aiWorkoutGeneratedSubtitle,
      description: description,
    );
  }
}
