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

/// Typed view over the stringly-typed food catalog maps.
///
/// The catalog (`meal_food_details_view.dart`) still hands the route two
/// plain maps:
/// [meal] is the schedule meal the CTA adds to, [food] is the selected
/// catalog food. This model is the only place that knows their string keys,
/// including the positional `ingredientName$i` / `ingredientAmount$i` /
/// `step$i` pairs, so the view and its section widgets never index a raw map.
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
  });

  /// `mObj` name, shown in the add-to-meal CTA.
  final String mealName;

  /// `dObj` name as the header renders it (`toString()`, so a missing name
  /// still shows the old `null` label instead of silently disappearing).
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

  factory FoodDetails.fromCatalog({
    required Map meal,
    required Map food,
  }) {
    final ingredients = <FoodIngredient>[];
    final steps = <String>[];
    for (var i = 1; i <= 4; i++) {
      final name = _field(food, 'ingredientName$i');
      final amount = _field(food, 'ingredientAmount$i');
      if (name != null && amount != null) {
        ingredients.add(FoodIngredient(name: name, amount: amount));
      }
      final step = _field(food, 'step$i');
      if (step != null) {
        steps.add(step);
      }
    }

    final nutrition = <NutritionFact>[];
    void addFact(String key, String image) {
      final value = _field(food, key);
      if (value != null) {
        nutrition.add(NutritionFact(image: image, value: value));
      }
    }

    addFact('kcal', 'assets/images/burn.png');
    addFact('fats', 'assets/images/egg.png');
    addFact('proteins', 'assets/images/proteins.png');
    addFact('carbs', 'assets/images/carbo.png');

    final rawScheduleImage =
        food['b_image']?.toString() ?? food['image']?.toString();
    final trimmedScheduleImage = rawScheduleImage?.trim();

    return FoodDetails(
      mealName: meal['name'].toString(),
      title: food['name'].toString(),
      scheduleFoodName: food['name']?.toString() ?? '',
      imagePath: _field(food, 'b_image') ?? _field(food, 'image'),
      description: _field(food, 'description'),
      facts: <String?>[_field(food, 'size'), _field(food, 'time')]
          .whereType<String>()
          .join(' · '),
      nutrition: nutrition,
      ingredients: ingredients,
      steps: steps,
      calories: _firstInt(food['kcal']?.toString() ?? ''),
      proteinGrams: _grams(food, 'proteins'),
      carbsGrams: _grams(food, 'carbs'),
      fatsGrams: _grams(food, 'fats'),
      scheduleImagePath:
          trimmedScheduleImage == null || trimmedScheduleImage.isEmpty
              ? null
              : trimmedScheduleImage,
      scheduleDescription: food['description']?.toString(),
    );
  }
}

/// A catalog field as display text: trimmed, with empty and literal `null`
/// values treated as absent.
String? _field(Map food, String key) {
  final value = food[key]?.toString().trim();
  if (value == null || value.isEmpty || value == 'null') {
    return null;
  }
  return value;
}

int _firstInt(String raw) {
  final match = RegExp(r'\d+').firstMatch(raw);
  if (match == null) {
    return 0;
  }
  return int.tryParse(match.group(0)!) ?? 0;
}

int? _grams(Map food, String key) {
  final raw = food[key];
  if (raw is num) {
    return raw.toInt();
  }
  final digits = RegExp(r'\d+').firstMatch(raw?.toString() ?? '');
  return int.tryParse(digits?.group(0) ?? '');
}
