import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/meal_planner/food_info_details_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the food real fields without fabricated sections', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: FoodInfoDetailsView(
          mObj: {'name': 'Breakfast'},
          dObj: {
            'name': 'Pancakes',
            'kcal': '230 kCal',
            'b_image': 'assets/images/m_3.png',
          },
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Pancakes'), findsOneWidget);
    expect(find.text('Add to Breakfast Meal'), findsOneWidget);
    expect(find.text('230 kCal'), findsOneWidget);
    expect(find.text('180 kCal'), findsNothing);
    expect(find.text('30g fats'), findsNothing);
    expect(find.text('Wheat Flour'), findsNothing);
    expect(
        find.text('Prepare all of the ingredients that needed'), findsNothing);
    expect(find.text('Ingredients That You\nWill Need'), findsNothing);
    expect(find.text('Step by Step'), findsNothing);
    expect(find.textContaining('Pancakes are some people'), findsNothing);
  });

  testWidgets('hides nutrition when the food has no nutrition values', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: FoodInfoDetailsView(
          mObj: {'name': 'Breakfast'},
          dObj: {
            'name': 'Water',
            'b_image': 'assets/images/m_3.png',
          },
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Water'), findsOneWidget);
    expect(find.text('Nutrition'), findsNothing);
    expect(find.text('180 kCal'), findsNothing);
    expect(find.text('30g fats'), findsNothing);
  });
}
