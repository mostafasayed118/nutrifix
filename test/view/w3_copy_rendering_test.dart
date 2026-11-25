import 'package:carousel_slider/carousel_slider.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations_en.dart';
import 'package:fitness_workout_app_1/river_meal/new/viewmodels/meal_plan_viewmodel.dart';
import 'package:fitness_workout_app_1/river_meal/new/views/meal_plan_result.dart';
import 'package:fitness_workout_app_1/view/login_and_register/what_your_goal_view.dart';
import 'package:fitness_workout_app_1/view/meal_planner/meal_food_details_view.dart';
import 'package:fitness_workout_app_1/view/meal_planner/meal_schedule_store.dart';
import 'package:fitness_workout_app_1/view/meal_planner/meal_schedule_view.dart';
import 'package:fitness_workout_app_1/view/workout_tracker/workout_detail_view.dart';
import 'package:fitness_workout_app_1/widget/meal_category_cell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../support/temp_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() => initIsolatedGetStorage('w3_copy_rendering'));
  setUp(() async {
    Get.reset();
    MealScheduleStore.resetForTest();
    await GetStorage().erase();
  });
  tearDown(MealScheduleStore.resetForTest);

  testWidgets('meal result empty state reads No meal plan generated',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Get.put(MealPlanViewModel());
    await tester.pumpWidget(
      GetMaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: MealPlanResult(),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('No meal plan generated'), findsOneWidget);
    expect(
      find.text(AppLocalizationsEn().aiWorkoutNoPlanGenerated),
      findsNothing,
    );
  });

  testWidgets('meal result empty state renders Arabic in RTL', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Get.put(MealPlanViewModel());
    await tester.pumpWidget(
      GetMaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: MealPlanResult(),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('لم يتم إنشاء خطة وجبات'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(MealPlanResult))),
      TextDirection.rtl,
    );
  });

  testWidgets('workout detail renders the Difficulty label', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: WorkoutDetailView(
          dObj: {
            'name': 'Full Body Workout',
            'exercises': '3 Sets',
            'time': '30 mins',
            'calories': 230,
            'schedule': 'Today, 07:00 PM',
          },
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Difficulty'), findsOneWidget);
    expect(find.text('Difficulity'), findsNothing);
  });

  testWidgets('meal schedule renders the Breakfast section title',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.runAsync(MealScheduleStore.load);
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: MealScheduleView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.text('Breakfast'), findsOneWidget);
    expect(find.text('BreakFast'), findsNothing);
  });

  testWidgets('Arabic meal schedule renders the corrected title in RTL',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.runAsync(MealScheduleStore.load);
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: MealScheduleView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.text('جدول الوجبات'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(MealScheduleView))),
      TextDirection.rtl,
    );
  });

  testWidgets('N25 renders exactly four category chips in order',
      (tester) async {
    tester.view.physicalSize = const Size(600, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: MealFoodDetailsView(eObj: {'name': 'Breakfast'}),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(MealCategoryCell), findsNWidgets(4));

    final en = AppLocalizationsEn();
    final labels = <String>[
      en.mealFoodCategorySalad,
      en.mealFoodCategoryCake,
      en.mealFoodCategoryPie,
      en.mealFoodCategorySmoothies,
    ];
    for (final label in labels) {
      expect(find.text(label), findsOneWidget);
    }
    final xs = [
      for (final label in labels) tester.getTopLeft(find.text(label)).dx,
    ];
    for (var i = 1; i < xs.length; i++) {
      expect(xs[i], greaterThan(xs[i - 1]),
          reason: 'chip ${i + 1} sits after chip $i');
    }
  });

  testWidgets('goal cards carry the corrected title and subtitle',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    const fullSubtitle =
        "I'm Skinny fat. I look thin but have \n no shape. I want to add lean\n muscle in the right way";
    final view = WhatYourGoalView();
    expect(view.goalArray[1]['subtitle'], fullSubtitle);
    expect(view.goalArray[2]['title'], 'Lose Fat');

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: view,
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.whatYourGoalTitleOne), findsOneWidget);

    final carousel = find.byType(CarouselSlider);
    await tester.drag(carousel, const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text(fullSubtitle), findsOneWidget);

    await tester.drag(carousel, const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Lose Fat'), findsOneWidget);
  });
}
