import 'package:image_picker/image_picker.dart';

import '../../../core/services/river_ai_service.dart';
import '../../../core/utils/app_strings.dart';

class NutritionAiService {
  final RiverAiService _aiService = RiverAiService();

  Future<Map<String, dynamic>> getNutritionValues(XFile file) async {
    const prompt =
        """Analyze this image for nutritional content with the following format: Title: {title} make new line.
          Description: {description} make new line.
          Sugar: {sugar}, Protein: {protein}, Fibers: {fibers}, Fats: {fats}.
          vitamin A: {vitamin A}, Vitamin C: {vitamin C}, Selenium: {selenium}, Magnesium: {magnesium}. 
          Format and get values as double and be sure to include units. after each value make new line.
         """;

    final response = await _aiService.analyzeImage(file, prompt);

    return {
      'title': AppStrings.aiCaloriesNutritionValues,
      'description': response,
      'sugar': extractNutritionValue(response, 'Sugar'),
      'protein': extractNutritionValue(response, 'Protein'),
      'fibers': extractNutritionValue(response, 'Fibers'),
      'fats': extractNutritionValue(response, 'Fats'),
    };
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
