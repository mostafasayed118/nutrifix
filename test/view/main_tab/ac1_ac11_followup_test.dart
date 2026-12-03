import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/river_calories/new/viewmodels/nutrition_controller.dart';
import 'package:nutrifix/river_calories/new/views/home_view.dart' as river_home;
import 'package:nutrifix/view/home/home_view.dart';
import 'package:nutrifix/view/meal_planner/meal_planner_view.dart';
import 'package:nutrifix/view/photo_progress/photo_progress_view.dart';
import 'package:nutrifix/view/reminder/home_page_reminder.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_tracker_view.dart';
import 'package:nutrifix/view/workout_tracker/workout_tracker_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/temp_storage.dart';
import '../../support/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedGetStorage('ac1_ac11_followup');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await GetStorage().erase();
    Get.reset();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    registerAppDependencies();
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.runAsync(() => container.read(cacheHelperProvider).init());

    await tester.pumpApp(
      GetMaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        getPages: AppRoutes.pages,
        routes: AppRoutes.legacyRoutes,
        initialRoute: AppRoutes.mainTab,
      ),
      container: container,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
  }

  Future<void> tapTab(WidgetTester tester, String label) async {
    await tester.tap(
      find
          .descendant(
            of: find.byType(BottomAppBar),
            matching: find.bySemanticsLabel(label),
          )
          .first,
    );
    await tester.pump();
  }

  Future<void> openDestination(WidgetTester tester, String label) async {
    await tapTab(tester, 'Workout');
    await tester.tap(find.text(label).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> tenSwitches(WidgetTester tester,
      {required bool endOnWorkout}) async {
    for (var i = 0; i < 10; i++) {
      final workout = endOnWorkout ? i.isOdd : i.isEven;
      await tapTab(tester, workout ? 'Workout' : 'Home');
    }
  }

  void expectInWorkoutTab(WidgetTester tester, Finder finder) {
    expect(finder, findsOneWidget);
    final navigator = Navigator.of(tester.element(finder));
    expect(
      navigator,
      same(Get.nestedKey(AppRoutes.workoutTab)!.currentState),
    );
  }

  testWidgets('AC1 Home scroll survives ten consecutive tab switches', (
    tester,
  ) async {
    await pumpApp(tester);

    final scroll = find
        .descendant(
          of: find.byType(HomeView),
          matching: find.byType(SingleChildScrollView),
        )
        .first;
    await tester.drag(scroll, const Offset(0, -300));
    await tester.pump();
    final position =
        find.descendant(of: scroll, matching: find.byType(Scrollable)).first;
    final before = tester.state<ScrollableState>(position).position.pixels;
    expect(before, greaterThan(0));

    await tenSwitches(tester, endOnWorkout: false);

    expect(find.byType(HomeView), findsOneWidget);
    expect(tester.state<ScrollableState>(position).position.pixels, before);
  });

  testWidgets('AC1 Meal Planner filter survives ten consecutive tab switches', (
    tester,
  ) async {
    await pumpApp(tester);
    await openDestination(tester, 'Meal Planner');
    expect(find.byType(MealPlannerView), findsOneWidget);

    await tester.tap(
      find.byWidgetPredicate((widget) => widget is DropdownButton<String>),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Breakfast').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Breakfast'), findsWidgets);

    await tenSwitches(tester, endOnWorkout: true);

    expect(find.byType(MealPlannerView), findsOneWidget);
    expect(find.text('Breakfast'), findsWidgets);
    expect(find.byType(BottomAppBar), findsOneWidget);
  });

  testWidgets(
      'AC1 Workout Tracker scroll survives ten consecutive tab switches', (
    tester,
  ) async {
    await pumpApp(tester);
    await openDestination(tester, 'Workout Tracker');
    expect(find.byType(WorkoutTrackerView), findsOneWidget);

    final scrollable = find
        .descendant(
          of: find.byType(WorkoutTrackerView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.drag(find.byType(WorkoutTrackerView), const Offset(0, -300));
    await tester.pump();
    final before = tester.state<ScrollableState>(scrollable).position.pixels;
    expect(before, greaterThan(0));

    await tenSwitches(tester, endOnWorkout: true);

    expect(find.byType(WorkoutTrackerView), findsOneWidget);
    expect(tester.state<ScrollableState>(scrollable).position.pixels, before);
  });

  testWidgets('AC11 Home destination retains state across tab switches', (
    tester,
  ) async {
    await pumpApp(tester);
    await openDestination(tester, 'Home');
    expectInWorkoutTab(tester, find.byType(HomeView));
    final before = tester.element(find.byType(HomeView));

    await tapTab(tester, 'Calories');
    await tapTab(tester, 'Workout');

    expectInWorkoutTab(tester, find.byType(HomeView));
    expect(tester.element(find.byType(HomeView)), same(before));
  });

  testWidgets('AC11 Sleep Tracker retains state across tab switches', (
    tester,
  ) async {
    await pumpApp(tester);
    await openDestination(tester, 'Sleep Tracker');
    expectInWorkoutTab(tester, find.byType(SleepTrackerView));
    final before = tester.element(find.byType(SleepTrackerView));

    await tapTab(tester, 'Home');
    await tapTab(tester, 'Workout');

    expectInWorkoutTab(tester, find.byType(SleepTrackerView));
    expect(tester.element(find.byType(SleepTrackerView)), same(before));
  });

  testWidgets('AC11 Photo Progress retains state across tab switches', (
    tester,
  ) async {
    await pumpApp(tester);
    await openDestination(tester, 'Progress Tracker');
    expectInWorkoutTab(tester, find.byType(PhotoProgressView));
    final before = tester.element(find.byType(PhotoProgressView));

    await tapTab(tester, 'Home');
    await tapTab(tester, 'Workout');

    expectInWorkoutTab(tester, find.byType(PhotoProgressView));
    expect(tester.element(find.byType(PhotoProgressView)), same(before));
  });

  testWidgets('AC11 Calories Estimation retains state across tab switches', (
    tester,
  ) async {
    Get.lazyPut<NutritionControllerNew>(() => NutritionControllerNew());
    await pumpApp(tester);
    await openDestination(tester, 'Calories Estimation');
    expectInWorkoutTab(tester, find.byType(river_home.HomeViewNew));
    final before = tester.element(find.byType(river_home.HomeViewNew));

    await tapTab(tester, 'Home');
    await tapTab(tester, 'Workout');

    expectInWorkoutTab(tester, find.byType(river_home.HomeViewNew));
    expect(tester.element(find.byType(river_home.HomeViewNew)), same(before));
  });

  testWidgets('AC11 Reminder retains state across tab switches',
      (tester) async {
    await pumpApp(tester);
    await openDestination(tester, 'Reminder');
    expectInWorkoutTab(tester, find.byType(HomePageReminder));
    final before = tester.element(find.byType(HomePageReminder));

    await tapTab(tester, 'Home');
    await tapTab(tester, 'Workout');

    expectInWorkoutTab(tester, find.byType(HomePageReminder));
    expect(tester.element(find.byType(HomePageReminder)), same(before));
  });
}
