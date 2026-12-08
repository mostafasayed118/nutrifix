import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/meal_planner/food_info_details_view.dart';
import 'package:nutrifix/view/meal_planner/meal_food_details_view.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_store.dart';
import 'package:nutrifix/view/meal_planner/models/food_details.dart';
import 'package:nutrifix/view/meal_planner/models/meal_catalog_item.dart';

import '../../support/pump_app.dart';
import '../../support/temp_storage.dart';

Widget _host(Widget home) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: home,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() => initIsolatedAppStorage('meal_typing'));
  setUp(() async {
    AppColor.isDark = false;
    MealScheduleStore.instance.resetForTest();
    await AppStorage().erase();
  });
  tearDown(() {
    AppColor.isDark = false;
    MealScheduleStore.instance.resetForTest();
  });

  group('MealFoodDetailsView typing', () {
    testWidgets('renders a complete typed model', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpApp(
        _host(
          const MealFoodDetailsView(
            eObj: MealCatalogItem(name: 'Breakfast'),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Breakfast'), findsOneWidget);
    });

    testWidgets('renders an empty model without null text', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpApp(
        _host(const MealFoodDetailsView(eObj: MealCatalogItem())),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.textContaining('null'), findsNothing);
    });
  });

  group('FoodInfoDetailsView typing', () {
    testWidgets('renders a complete typed model', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpApp(
        _host(
          const FoodInfoDetailsView(
            mObj: MealCatalogItem(name: 'Breakfast'),
            dObj: MealCatalogItem(
              name: 'Pancakes',
              kcal: '230 kCal',
              bigImage: 'assets/images/bed.png',
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Pancakes'), findsOneWidget);
      expect(find.text('Add to Breakfast Meal'), findsOneWidget);
    });

    testWidgets('renders an empty model without null text', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpApp(
        _host(
          const FoodInfoDetailsView(
            mObj: MealCatalogItem(),
            dObj: MealCatalogItem(),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.textContaining('null'), findsNothing);
    });

    test('FoodDetails.fromCatalog reads typed catalog fields', () {
      final details = FoodDetails.fromCatalog(
        meal: const MealCatalogItem(name: 'Lunch'),
        food: const MealCatalogItem(
          name: 'Salmon',
          size: 'Medium',
          time: '20 mins',
          kcal: '120 kCal',
          ingredients: [
            FoodIngredient(name: 'Rice', amount: '100grm'),
          ],
          steps: ['Cook rice'],
        ),
      );
      expect(details.mealName, 'Lunch');
      expect(details.title, 'Salmon');
      expect(details.ingredients.single.name, 'Rice');
      expect(details.steps.single, 'Cook rice');
      expect(details.calories, 120);
    });
  });
}
