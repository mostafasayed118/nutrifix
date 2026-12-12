import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_ar.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';
import 'package:nutrifix/view/meal_planner/food_info_details_view.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_store.dart';
import 'package:nutrifix/view/meal_planner/models/food_details.dart';
import 'package:nutrifix/view/meal_planner/models/meal_catalog_item.dart';

import '../../support/pump_app.dart';
import '../../support/temp_storage.dart';

const _ingredientsTitle = 'Ingredients That You\nWill Need';
const _stepsTitle = 'Step by Step';
const _ingredients = <String>[
  'Wheat Flour',
  'Sugar',
  'Baking Soda',
  'Eggs',
];
const _amounts = <String>['100grm', '3 tbsp', '2tsp', '2 items'];
const _steps = <String>[
  'Prepare all of the ingredients that needed',
  'Mix flour, sugar, salt, and baking powder',
  'In a seperate place, mix the eggs and liquid milk until blended',
  'Put the egg and milk mixture into the dry ingredients, Stir until smooth and smooth',
];

MealCatalogItem _pancakeFood(AppLocalizations l10n) => MealCatalogItem(
      name: l10n.mealFoodNameBlueberryPancake,
      bigImage: 'assets/images/pancake_1.png',
      kcal: l10n.mealFoodKcal(230),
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
    );

Future<void> _pump(
  WidgetTester tester, {
  required MealCatalogItem dObj,
  Size size = const Size(390, 844),
  Locale locale = const Locale('en'),
  bool dark = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpApp(
    MaterialApp(
      theme: ThemeData(
        brightness: dark ? Brightness.dark : Brightness.light,
        extensions: [dark ? AppColorTheme.dark : AppColorTheme.light],
      ),
      navigatorKey: AppRoutes.rootNavigatorKey,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: FoodInfoDetailsView(
        mObj: const MealCatalogItem(name: 'Breakfast'),
        dObj: dObj,
      ),
    ),
  );
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() => initIsolatedAppStorage('food_info_details'));
  setUp(() async {
    MealScheduleStore.instance.resetForTest();
    await AppStorage().erase();
  });
  tearDown(() {
    MealScheduleStore.instance.resetForTest();
  });

  testWidgets('renders the food real fields without fabricated sections', (
    tester,
  ) async {
    await _pump(tester,
        dObj: const MealCatalogItem(
          name: 'Pancakes',
          kcal: '230 kCal',
          bigImage: 'assets/images/m_3.png',
        ),
        size: const Size(800, 1200));

    expect(tester.takeException(), isNull);
    expect(find.text('Pancakes'), findsOneWidget);
    expect(find.text('Add to Breakfast Meal'), findsOneWidget);
    expect(find.text('230 kCal'), findsOneWidget);
    expect(find.text('180 kCal'), findsNothing);
    expect(find.text('30g fats'), findsNothing);
    expect(find.text('Wheat Flour'), findsNothing);
    expect(
        find.text('Prepare all of the ingredients that needed'), findsNothing);
    expect(find.text(_ingredientsTitle), findsNothing);
    expect(find.text(_stepsTitle), findsNothing);
    expect(find.textContaining('Pancakes are some people'), findsNothing);
  });

  testWidgets('hides nutrition when the food has no nutrition values', (
    tester,
  ) async {
    await _pump(tester,
        dObj: const MealCatalogItem(
          name: 'Water',
          bigImage: 'assets/images/m_3.png',
        ),
        size: const Size(800, 1200));

    expect(tester.takeException(), isNull);
    expect(find.text('Water'), findsOneWidget);
    expect(find.text('Nutrition'), findsNothing);
    expect(find.text('180 kCal'), findsNothing);
    expect(find.text('30g fats'), findsNothing);
  });

  testWidgets(
      'renders four ingredients and four steps in order for a pancake food',
      (tester) async {
    await _pump(tester, dObj: _pancakeFood(AppLocalizationsEn()));

    expect(tester.takeException(), isNull);
    expect(find.text(_ingredientsTitle), findsOneWidget);
    expect(find.text('4 Items'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      expect(find.text(_ingredients[i]), findsOneWidget);
      expect(find.text(_amounts[i]), findsOneWidget);
    }
    expect(find.text(_stepsTitle), findsOneWidget);
    expect(find.text('4 Steps'), findsOneWidget);
    for (final step in _steps) {
      expect(find.text(step), findsOneWidget, reason: 'exact ARB step wording');
    }

    final ingredientY = [
      for (final name in _ingredients) tester.getTopLeft(find.text(name)).dy,
    ];
    final stepY = [
      for (final step in _steps) tester.getTopLeft(find.text(step)).dy,
    ];
    for (var i = 1; i < 4; i++) {
      expect(ingredientY[i], greaterThan(ingredientY[i - 1]),
          reason: 'ingredient row ${i + 1} follows row $i');
      expect(stepY[i], greaterThan(stepY[i - 1]),
          reason: 'step ${i + 1} follows step $i');
    }
    expect(stepY.first, greaterThan(ingredientY.last),
        reason: 'Steps section sits below Ingredients');
  });

  for (final food in ['Salmon Nigiri', 'Canai Bread']) {
    testWidgets('hides both sections for $food', (tester) async {
      await _pump(tester,
          dObj: MealCatalogItem(
            name: food,
            image: 'assets/images/f_2.png',
            size: 'Medium',
            time: '20 mins',
            kcal: '120 kCal',
          ));

      expect(tester.takeException(), isNull);
      expect(find.text(food), findsOneWidget);
      expect(find.text(_ingredientsTitle), findsNothing);
      expect(find.text('4 Items'), findsNothing);
      expect(find.text(_stepsTitle), findsNothing);
      expect(find.text('4 Steps'), findsNothing);
      for (final name in _ingredients) {
        expect(find.text(name), findsNothing);
      }
      for (final step in _steps) {
        expect(find.text(step), findsNothing);
      }
    });
  }

  for (final entry in <MapEntry<String, Size>>[
    const MapEntry<String, Size>('compact', Size(390, 844)),
    const MapEntry<String, Size>('expanded', Size(1024, 1366)),
  ]) {
    for (final dark in <bool>[false, true]) {
      testWidgets(
          'recipe sections render without overflow at ${entry.key} '
          '${dark ? 'dark' : 'light'}', (tester) async {
        await _pump(tester,
            dObj: _pancakeFood(AppLocalizationsEn()),
            size: entry.value,
            dark: dark);

        expect(tester.takeException(), isNull);
        expect(find.text(_ingredientsTitle), findsOneWidget);
        expect(find.text(_stepsTitle), findsOneWidget);
        expect(find.text('Add to Breakfast Meal'), findsOneWidget);
      });
    }
  }

  testWidgets('Arabic renders the localized sections in RTL', (tester) async {
    final ar = AppLocalizationsAr();
    await _pump(tester, dObj: _pancakeFood(ar), locale: const Locale('ar'));

    expect(tester.takeException(), isNull);
    expect(
      Directionality.of(tester.element(find.byType(FoodInfoDetailsView))),
      TextDirection.rtl,
    );
    expect(find.text(ar.foodInfoIngredientsTitle), findsOneWidget);
    expect(find.text(ar.foodInfoIngredientsCount(4)), findsOneWidget);
    expect(find.text(ar.foodInfoStepByStep), findsOneWidget);
    expect(find.text(ar.foodInfoStepsCount(4)), findsOneWidget);
    expect(find.text(ar.foodInfoIngredientFlour), findsOneWidget);
    expect(find.text(ar.foodInfoAmountGrams), findsOneWidget);
    expect(find.text(ar.foodInfoStepMixEggsMilk), findsOneWidget);
  });

  testWidgets('Add to meal flow still works with the new sections',
      (tester) async {
    await tester.runAsync(MealScheduleStore.instance.load);
    await _pump(tester, dObj: _pancakeFood(AppLocalizationsEn()));

    expect(find.text(_ingredientsTitle), findsOneWidget);
    expect(find.text(_stepsTitle), findsOneWidget);

    await tester.tap(find.text('Add to Breakfast Meal'));
    await tester.pumpAndSettle();
    expect(find.text('Add to which meal?'), findsOneWidget);

    await tester.tap(find.text('Lunch').last);
    await tester.pumpAndSettle();

    expect(find.text('Added to Lunch'), findsOneWidget);
    expect(MealScheduleStore.instance.entries.single.foodName,
        AppLocalizationsEn().mealFoodNameBlueberryPancake);
  });
}
