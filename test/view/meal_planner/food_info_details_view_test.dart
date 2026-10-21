import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/meal_planner/food_info_details_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the food title and the add to meal control', (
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
            'kcal': '180 kCal',
            'b_image': 'assets/images/m_3.png',
          },
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Pancakes'), findsOneWidget);
    expect(find.text('Add to Breakfast Meal'), findsOneWidget);
  });
}
