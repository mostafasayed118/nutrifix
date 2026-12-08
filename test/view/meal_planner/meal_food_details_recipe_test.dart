import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/meal_planner/meal_food_details_view.dart';
import 'package:nutrifix/view/meal_planner/models/meal_catalog_item.dart';
import 'package:nutrifix/widget/meal_recommend_cell.dart';

import '../../support/pump_app.dart';

void main() {
  setUp(() => AppColor.isDark = false);
  tearDown(() => AppColor.isDark = false);

  testWidgets('recipe sections travel only with the two pancake food maps', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpApp(
      MaterialApp(
        navigatorKey: navigatorKey,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home:
            const MealFoodDetailsView(eObj: MealCatalogItem(name: 'Breakfast')),
      ),
    );
    await tester.pump();

    Future<void> openFood(String name, {bool recommend = false}) async {
      final Finder target;
      if (recommend) {
        final cell = find.ancestor(
          of: find.text(name),
          matching: find.byType(MealRecommendCell),
        );
        target = find.descendant(of: cell, matching: find.text('View'));
      } else {
        target = find.text(name).first;
      }
      await tester.ensureVisible(target);
      await tester.pump();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    Future<void> goBack() async {
      navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
    }

    await openFood('Blueberry Pancake');
    expect(tester.takeException(), isNull);
    expect(find.text('Ingredients That You\nWill Need'), findsOneWidget);
    expect(find.text('4 Items'), findsOneWidget);
    expect(find.text('Wheat Flour'), findsOneWidget);
    expect(find.text('Step by Step'), findsOneWidget);
    expect(find.text('4 Steps'), findsOneWidget);
    await goBack();

    await openFood('Salmon Nigiri');
    expect(find.text('Ingredients That You\nWill Need'), findsNothing);
    expect(find.text('Step by Step'), findsNothing);
    expect(find.text('Wheat Flour'), findsNothing);
    await goBack();

    await openFood('Honey Pancake', recommend: true);
    expect(find.text('Ingredients That You\nWill Need'), findsOneWidget);
    expect(find.text('Step by Step'), findsOneWidget);
    await goBack();

    await openFood('Canai Bread', recommend: true);
    expect(find.text('Ingredients That You\nWill Need'), findsNothing);
    expect(find.text('Step by Step'), findsNothing);
    expect(find.text('Wheat Flour'), findsNothing);
  });
}
