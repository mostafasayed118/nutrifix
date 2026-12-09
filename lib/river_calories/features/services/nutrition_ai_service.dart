import 'package:image_picker/image_picker.dart';

import 'package:nutrifix/core/services/river_ai_service.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';

class NutritionAiService {
  NutritionAiService(this._aiService);

  static const int maxResponseLength = 20000;

  final RiverAiService _aiService;

  Future<Map<String, dynamic>> getNutritionValues(XFile file,
      {AppLocalizations? l10n}) async {
    const prompt =
        """Analyze this image for nutritional content with the following format: Title: {title} make new line.
          Description: {description} make new line.
          Sugar: {sugar}, Protein: {protein}, Fibers: {fibers}, Fats: {fats}.
          vitamin A: {vitamin A}, Vitamin C: {vitamin C}, Selenium: {selenium}, Magnesium: {magnesium}. 
          Format and get values as double and be sure to include units. after each value make new line.
         """;

    final response = await _aiService.analyzeImage(file, prompt);
    return parseNutritionResponse(response, l10n: l10n);
  }

  Map<String, dynamic> parseNutritionResponse(String response,
      {AppLocalizations? l10n}) {
    final trimmed = response.trim();
    if (trimmed.isEmpty) {
      throw Exception('Nutrition response is empty.');
    }
    if (trimmed.length > maxResponseLength) {
      throw Exception('Nutrition response is too long.');
    }

    final cleaned = trimmed.replaceAll(RegExp(r'[*#]'), '');
    final lines = cleaned.split('\n');
    final titlePattern = RegExp(
      r'^\s*Title\s*:\s*(.*)$',
      caseSensitive: false,
    );
    final descriptionPattern = RegExp(
      r'^\s*Description\s*:\s*(.*)$',
      caseSensitive: false,
    );

    var title = '';
    final descriptionLines = <String>[];
    final fallbackLines = <String>[];
    var collectingDescription = false;
    for (final line in lines) {
      final titleMatch = titlePattern.firstMatch(line);
      if (titleMatch != null) {
        title = titleMatch.group(1)!.trim();
        continue;
      }
      final descriptionMatch = descriptionPattern.firstMatch(line);
      if (descriptionMatch != null) {
        collectingDescription = true;
        final firstLine = descriptionMatch.group(1)!.trim();
        if (firstLine.isNotEmpty) {
          descriptionLines.add(firstLine);
        }
        continue;
      }
      if (_isNutrientLine(line)) {
        collectingDescription = false;
        continue;
      }
      final text = line.trim();
      if (text.isEmpty) continue;
      fallbackLines.add(text);
      if (collectingDescription) {
        descriptionLines.add(text);
      }
    }

    final description =
        (descriptionLines.isEmpty ? fallbackLines : descriptionLines)
            .join('\n')
            .trim();

    return {
      'title': title.isEmpty
          ? (l10n ?? AppLocalizationsEn()).aiCaloriesNutritionValues
          : title,
      'description': description,
      'sugar': extractNutritionValue(cleaned, 'Sugar'),
      'protein': extractNutritionValue(cleaned, 'Protein'),
      'fibers': extractNutritionValue(cleaned, 'Fibers'),
      'fats': extractNutritionValue(cleaned, 'Fats'),
    };
  }

  bool _isNutrientLine(String line) {
    return RegExp(
      r'^\s*(sugar|protein|fibers|fats|fat|vitamin\s*a|vitamin\s*c|selenium|magnesium|calories)\s*:',
      caseSensitive: false,
    ).hasMatch(line);
  }

  String extractNutritionValue(String response, String nutrient) {
    final regex = RegExp(
      '$nutrient:\\s*(\\d+(?:\\.\\d+)?\\s*\\S*)',
      caseSensitive: false,
    );

    final match = regex.firstMatch(response);
    return match?.group(1) ?? '';
  }
}
