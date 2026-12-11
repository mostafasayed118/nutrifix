import 'package:nutrifix/view/meal_planner/models/food_details.dart';

/// Typed data for one meal catalog entry.
///
/// Replaces the untyped `Map` the meal cells, the catalog view and the food
/// details view used to pass around: missing fields used to render the
/// literal text `null` (or throw when a non-text value was handed to a
/// `Text` widget). Every field here has a safe empty/null default, so a
/// partially known item renders gracefully instead.
class MealCatalogItem {
  const MealCatalogItem({
    this.name = '',
    this.image = '',
    this.bigImage = '',
    this.size = '',
    this.time = '',
    this.kcal = '',
    this.number = '',
    this.description = '',
    this.fats = '',
    this.proteins = '',
    this.carbs = '',
    this.ingredients = const <FoodIngredient>[],
    this.steps = const <String>[],
    this.brand = '',
    this.nutritionLines = const <String>[],
  });

  final String name;
  final String image;

  /// The large hero image (`b_image` map key), when the item has one.
  final String bigImage;
  final String size;
  final String time;

  /// The calories label as display text, e.g. `230 kCal`.
  final String kcal;

  /// The foods-count label (`number` map key) shown by the find-eat cell.
  final String number;
  final String description;
  final String fats;
  final String proteins;
  final String carbs;
  final List<FoodIngredient> ingredients;
  final List<String> steps;

  /// Brand as reported by the food source (live search results only;
  /// empty for catalog entries and manual foods).
  final String brand;

  /// Pre-localized nutrition lines carrying both bases where the source
  /// provided them (e.g. `546 kcal · per 100 g`). Empty when the entry
  /// has no structured nutrition to expand.
  final List<String> nutritionLines;

  /// Parses a legacy catalog map into the typed model, keeping the old
  /// lenient behavior: unknown or wrong-typed values become empty instead
  /// of throwing, and the positional ingredient/step pairs are collected
  /// in order.
  factory MealCatalogItem.fromMap(Map<String, dynamic> map) {
    String field(String key) => map[key]?.toString() ?? '';
    final ingredients = <FoodIngredient>[];
    final steps = <String>[];
    for (var i = 1; i <= 4; i++) {
      final name = map['ingredientName$i']?.toString();
      final amount = map['ingredientAmount$i']?.toString();
      if (name != null && amount != null) {
        ingredients.add(FoodIngredient(name: name, amount: amount));
      }
      final step = map['step$i']?.toString();
      if (step != null) {
        steps.add(step);
      }
    }
    return MealCatalogItem(
      name: field('name'),
      image: field('image'),
      bigImage: field('b_image'),
      size: field('size'),
      time: field('time'),
      kcal: field('kcal'),
      number: field('number'),
      description: field('description'),
      fats: field('fats'),
      proteins: field('proteins'),
      carbs: field('carbs'),
      ingredients: ingredients,
      steps: steps,
    );
  }
}
