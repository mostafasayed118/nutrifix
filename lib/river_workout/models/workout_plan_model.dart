import 'package:fitness_workout_app_1/core/utils/app_strings.dart';

class InvalidPlanResponseException implements Exception {
  const InvalidPlanResponseException(this.message);

  final String message;

  @override
  String toString() => 'InvalidPlanResponseException: $message';
}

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
    if (response.trim().length > maxResponseLength) {
      throw const InvalidPlanResponseException('Response is too long.');
    }
    final cleaned = response.replaceAll(RegExp(r'[*#]'), '').trim();
    if (cleaned.isEmpty) {
      throw const InvalidPlanResponseException('Response is empty.');
    }
    if (_looksLikeRefusal(cleaned)) {
      throw const InvalidPlanResponseException('Model refused the request.');
    }

    final titleMatch = RegExp(
      r'^\s*Title\s*:\s*(.+)$',
      multiLine: true,
      caseSensitive: false,
    ).firstMatch(cleaned);
    final descriptionMatch = RegExp(
      r'^\s*Description\s*:\s*(.*)$',
      multiLine: true,
      caseSensitive: false,
    ).firstMatch(cleaned);

    final explicitTitle = titleMatch?.group(1)?.trim() ?? '';
    final String title;
    if (explicitTitle.isNotEmpty) {
      title = explicitTitle;
    } else if (descriptionMatch != null) {
      title = AppStrings.aiWorkoutGeneratedTitle;
    } else {
      title = cleaned
          .split('\n')
          .map((line) => line.trim())
          .firstWhere((line) => line.isNotEmpty);
    }

    final String description;
    if (descriptionMatch != null) {
      final firstLine = descriptionMatch.group(1)!.trim();
      final rest = cleaned.substring(descriptionMatch.end).trim();
      description = [firstLine, if (rest.isNotEmpty) rest]
          .where((part) => part.isNotEmpty)
          .join('\n')
          .trim();
    } else if (titleMatch != null) {
      description = cleaned.replaceFirst(titleMatch.group(0)!, '').trim();
    } else {
      description = cleaned;
    }
    if (description.isEmpty) {
      throw const InvalidPlanResponseException('Response has no plan body.');
    }

    return WorkoutPlan(
      title: title,
      subtitle: AppStrings.aiWorkoutGeneratedSubtitle,
      description: description,
    );
  }

  static WorkoutPlan? fromStoredMap(Object? value) {
    if (value is! Map) return null;
    final title = value['title'];
    final subtitle = value['subtitle'];
    final description = value['description'];
    if (title is! String ||
        subtitle is! String ||
        description is! String ||
        title.trim().isEmpty ||
        description.trim().isEmpty) {
      return null;
    }
    return WorkoutPlan(
      title: title,
      subtitle: subtitle,
      description: description,
    );
  }

  static bool _looksLikeRefusal(String text) {
    final lower = text.toLowerCase();
    const markers = <String>[
      "i'm sorry",
      'i am sorry',
      "i can't",
      'i cannot',
      'i can not',
      'as an ai',
      "can't help",
      'cannot help',
      'unable to assist',
      'unable to help',
    ];
    return markers.any(lower.contains);
  }
}
