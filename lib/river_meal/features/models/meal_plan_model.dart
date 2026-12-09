import 'package:nutrifix/core/ai/plan_document.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';

export 'package:nutrifix/core/ai/plan_document.dart'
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

  factory MealPlan.fromApiResponse(String response, {AppLocalizations? l10n}) {
    final document = parsePlanDocument(
      response,
      fallbackTitle: (l10n ?? AppLocalizationsEn()).aiMealGeneratedTitle,
      maxResponseLength: maxResponseLength,
    );
    return MealPlan(
      title: document.title,
      subtitle: (l10n ?? AppLocalizationsEn()).aiMealGeneratedSubtitle,
      description: document.description,
    );
  }

  static MealPlan? fromStoredMap(Object? value, {AppLocalizations? l10n}) {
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
      subtitle: (l10n ?? AppLocalizationsEn()).aiMealGeneratedSubtitle,
      description: description,
    );
  }
}
