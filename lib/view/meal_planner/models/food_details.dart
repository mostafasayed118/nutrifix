import 'package:nutrifix/view/meal_planner/models/meal_catalog_item.dart';

/// One macro chip in the food details nutrition strip.
class NutritionFact {
  const NutritionFact({required this.image, required this.value});

  final String image;
  final String value;
}

/// One ingredient row of the recipe section.
class FoodIngredient {
  const FoodIngredient({required this.name, required this.amount});

  final String name;
  final String amount;
}

/// Typed view over the food catalog entries.
///
/// [meal] is the schedule meal the CTA adds to, [food] is the selected
/// catalog food. Both arrive as typed [MealCatalogItem]s, so this model
/// only derives the display and schedule values from typed fields.
class FoodDetails {
  const FoodDetails({
    required this.mealName,
    required this.title,
    required this.scheduleFoodName,
    required this.imagePath,
    required this.description,
    required this.facts,
    required this.nutrition,
    required this.ingredients,
    required this.steps,
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatsGrams,
    required this.scheduleImagePath,
    required this.scheduleDescription,
    this.brand,
    this.nutritionLines = const <String>[],
  });

  /// `mObj` name, shown in the add-to-meal CTA.
  final String mealName;

  /// The selected food name as the header renders it (empty when absent,
  /// never the literal `null` the old map rendering produced).
  final String title;

  /// `dObj` name as the schedule entry stores it (empty when absent).
  final String scheduleFoodName;

  /// Hero image: the detail image first, the catalog thumbnail second.
  final String? imagePath;

  final String? description;

  /// `size · time` line, empty when neither field exists.
  final String facts;

  final List<NutritionFact> nutrition;
  final List<FoodIngredient> ingredients;
  final List<String> steps;

  /// First number in the `kcal` label, 0 when there is none.
  final int calories;

  /// Macro grams when the catalog value carries a number.
  final int? proteinGrams;
  final int? carbsGrams;
  final int? fatsGrams;

  /// Image and description captured on the schedule entry, before trimming.
  final String? scheduleImagePath;
  final String? scheduleDescription;

  /// Brand from the food source, when present; the header shows it
  /// instead of the default byline.
  final String? brand;

  /// Both-basis nutrition lines from live search results, when present.
  final List<String> nutritionLines;

  factory FoodDetails.fromCatalog({
    required MealCatalogItem meal,
    required MealCatalogItem food,
  }) {
    final ingredients = <FoodIngredient>[
      for (final ingredient in food.ingredients)
        if (_clean(ingredient.name) != null &&
            _clean(ingredient.amount) != null)
          FoodIngredient(
            name: _clean(ingredient.name)!,
            amount: _clean(ingredient.amount)!,
          ),
    ];
    final steps = <String>[
      for (final step in food.steps)
        if (_clean(step) != null) _clean(step)!,
    ];

    final nutrition = <NutritionFact>[];
    void addFact(String value, String image) {
      final cleaned = _clean(value);
      if (cleaned != null) {
        nutrition.add(NutritionFact(image: image, value: cleaned));
      }
    }

    addFact(food.kcal, 'assets/images/burn.png');
    addFact(food.fats, 'assets/images/egg.png');
    addFact(food.proteins, 'assets/images/proteins.png');
    addFact(food.carbs, 'assets/images/carbo.png');

    final rawScheduleImage =
        food.bigImage.isNotEmpty ? food.bigImage : food.image;
    final trimmedScheduleImage = rawScheduleImage.trim();

    return FoodDetails(
      mealName: meal.name,
      title: food.name,
      scheduleFoodName: food.name,
      imagePath: _clean(food.bigImage) ?? _clean(food.image),
      description: _clean(food.description),
      facts: <String?>[_clean(food.size), _clean(food.time)]
          .whereType<String>()
          .join(' · '),
      nutrition: nutrition,
      ingredients: ingredients,
      steps: steps,
      calories: _firstInt(food.kcal),
      proteinGrams: _grams(food.proteins),
      carbsGrams: _grams(food.carbs),
      fatsGrams: _grams(food.fats),
      scheduleImagePath:
          trimmedScheduleImage.isEmpty ? null : trimmedScheduleImage,
      scheduleDescription: food.description.isEmpty ? null : food.description,
      brand: _clean(food.brand),
      nutritionLines: <String>[
        for (final line in food.nutritionLines)
          if (_clean(line) != null) _clean(line)!,
      ],
    );
  }
}

/// A catalog field as display text: trimmed, with empty and literal `null`
/// values treated as absent.
String? _clean(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty || trimmed == 'null') {
    return null;
  }
  return trimmed;
}

int _firstInt(String raw) {
  final match = RegExp(r'\d+').firstMatch(raw);
  if (match == null) {
    return 0;
  }
  return int.tryParse(match.group(0)!) ?? 0;
}

int? _grams(String raw) {
  final digits = RegExp(r'\d+').firstMatch(raw);
  return int.tryParse(digits?.group(0) ?? '');
}
