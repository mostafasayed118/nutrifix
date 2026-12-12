import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';
import 'package:nutrifix/view/meal_planner/food_info_details_view.dart';
import 'package:nutrifix/view/meal_planner/models/food_details.dart';
import 'package:nutrifix/view/meal_planner/models/meal_catalog_item.dart';

import '../../support/pump_app.dart';

// Phase 4 note: the meal search screen no longer carries a static food
// catalog. Recipe sections therefore travel only with a details item
// that actually carries ingredients/steps, which is what this contract
// now pins directly on the details view.
Future<void> _pumpFood(
  WidgetTester tester,
  MealCatalogItem food,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpApp(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: FoodInfoDetailsView(
        mObj: const MealCatalogItem(name: 'Breakfast'),
        dObj: food,
      ),
    ),
  );
  await tester.pump();
}

void main() {
  final l10n = AppLocalizationsEn();

  testWidgets('recipe sections show when the food carries a recipe', (
    tester,
  ) async {
    await _pumpFood(
      tester,
      MealCatalogItem(
        name: l10n.mealFoodNameBlueberryPancake,
        ingredients: [
          FoodIngredient(
              name: l10n.foodInfoIngredientFlour,
              amount: l10n.foodInfoAmountGrams),
          FoodIngredient(
              name: l10n.foodInfoIngredientSugar,
              amount: l10n.foodInfoAmountTablespoon),
          FoodIngredient(
              name: l10n.foodInfoIngredientBakingSoda,
              amount: l10n.foodInfoAmountTeaspoon),
          FoodIngredient(
              name: l10n.foodInfoIngredientEggs,
              amount: l10n.foodInfoAmountItems),
        ],
        steps: [
          l10n.foodInfoStepPrepare,
          l10n.foodInfoStepMixDry,
          l10n.foodInfoStepMixEggsMilk,
          l10n.foodInfoStepCombine,
        ],
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Ingredients That You\nWill Need'), findsOneWidget);
    expect(find.text('4 Items'), findsOneWidget);
    expect(find.text('Wheat Flour'), findsOneWidget);
    expect(find.text('Step by Step'), findsOneWidget);
    expect(find.text('4 Steps'), findsOneWidget);
  });

  testWidgets('recipe sections stay absent when the food has none', (
    tester,
  ) async {
    await _pumpFood(
      tester,
      MealCatalogItem(name: l10n.mealFoodNameSalmonNigiri),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Ingredients That You\nWill Need'), findsNothing);
    expect(find.text('Step by Step'), findsNothing);
    expect(find.text('Wheat Flour'), findsNothing);
  });
}
