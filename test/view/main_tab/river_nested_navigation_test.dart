import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/auth/local_auth.dart';
import 'package:nutrifix/core/controller/bmi_controller.dart';
import 'package:nutrifix/core/controller/water_controller.dart';
import 'package:nutrifix/core/data/repositories/authentication_repository.dart';
import 'package:nutrifix/core/settings/ai_consent.dart';
import 'package:nutrifix/core/settings/user_data_reset.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/ui/saved_requests_page.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';
import 'package:nutrifix/notification/local_notification_service.dart';
import 'package:nutrifix/river_calories/features/models/nutrition_model.dart';
import 'package:nutrifix/river_calories/features/viewmodels/nutrition_controller.dart';
import 'package:nutrifix/river_calories/features/views/home_view.dart';
import 'package:nutrifix/river_calories/features/views/nutrition_view.dart';
import 'package:nutrifix/river_calories/features/views/saved_requests_view.dart';
import 'package:nutrifix/river_meal/features/models/meal_plan_model.dart';
import 'package:nutrifix/river_meal/features/views/home_page_meal.dart';
import 'package:nutrifix/river_meal/features/views/meal_plan_form.dart';
import 'package:nutrifix/river_meal/features/views/meal_plan_result.dart';
import 'package:nutrifix/river_workout/features/models/workout_plan_model.dart';
import 'package:nutrifix/river_workout/features/views/home_page_workout.dart';
import 'package:nutrifix/river_workout/features/views/workout_plan_form.dart';
import 'package:nutrifix/river_workout/features/views/workout_plan_result.dart';
import 'package:nutrifix/view/bmi/home_page_bmi.dart';
import 'package:nutrifix/view/bmi/result_page.dart';
import 'package:nutrifix/view/login_and_register/login_view.dart';
import 'package:nutrifix/view/main_tab/main_tab_view.dart';
import 'package:nutrifix/view/main_tab/select_view.dart';
import 'package:nutrifix/view/water_tracker/water_tracker_view.dart';
import 'package:nutrifix/widget/generate_plans.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/pump_app.dart';
import '../../support/temp_storage.dart';

class _NoopAuthRepository extends AuthenticationRepository {
  @override
  Future<void> signOut() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final l10n = AppLocalizationsEn();

  setUpAll(() async {
    await initIsolatedAppStorage('river_nested_navigation');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage().erase();
    AiConsent.resetCache();
  });

  tearDown(() {
    LocalAuth.enabled = false;
    UserDataReset.cancelNotifications = LocalNotificationService.cancelAll;
    UserDataReset.resetConsentCache = AiConsent.resetCache;
    UserDataReset.resetActiveSessionProbe();
    MainTabView.onExitOverride = null;
  });

  Future<ProviderContainer> pumpApp(
    WidgetTester tester, {
    Size size = const Size(900, 1800),
    List<Override> overrides = const <Override>[],
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    registerAppDependencies();

    final container = ProviderContainer(overrides: overrides);
    addTearDown(container.dispose);

    await tester.pumpApp(
      MaterialApp(
        navigatorKey: AppRoutes.rootNavigatorKey,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        onGenerateRoute: AppRoutes.routeFor,
        routes: AppRoutes.legacyRoutes,
        initialRoute: AppRoutes.mainTab,
      ),
      container: container,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    return container;
  }

  Future<void> pumpRoute(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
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

  Finder assetIcon(String asset) {
    return find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName == asset,
    );
  }

  void expectScreenInTab(WidgetTester tester, Type type, int tabId) {
    final finder = find.byType(type);
    expect(finder, findsOneWidget, reason: '$type is not on screen');
    expect(
      Navigator.of(tester.element(finder)),
      same(AppRoutes.nestedKey(tabId)!.currentState),
      reason: '$type is not in tab $tabId',
    );
    expect(find.byType(BottomAppBar), findsOneWidget);
  }

  void expectPushedSelectViewInTab(WidgetTester tester, int tabId) {
    final pushed = find.byWidgetPredicate(
      (widget) => widget is SelectView && !widget.isTabRoot,
    );
    expect(pushed, findsOneWidget);
    expect(
      Navigator.of(tester.element(pushed)),
      same(AppRoutes.nestedKey(tabId)!.currentState),
      reason: 'pushed SelectView is not in tab $tabId',
    );
    expect(find.byType(BottomAppBar), findsOneWidget);
  }

  Future<void> openSelectViewFrom(WidgetTester tester, Type screen) async {
    final dots = find.descendant(
      of: find.byType(screen),
      matching: assetIcon(AppAssets.twoDotsIcon),
    );
    expect(dots, findsWidgets, reason: '$screen has no two-dots action');
    await tester.tap(dots.last);
    await pumpRoute(tester);
  }

  Future<void> openMealHome(WidgetTester tester) async {
    await tapTab(tester, 'Workout');
    await tester.tap(find.text(AppStrings.mealPlanner).first);
    await pumpRoute(tester);

    final generate = find.descendant(
      of: find.byType(PlanGeneratorWidget),
      matching: find.text(l10n.planGenerate),
    );
    await tester.ensureVisible(generate);
    await tester.pump();
    await tester.tap(generate);
    await pumpRoute(tester);

    expectScreenInTab(tester, MealHomePage, AppRoutes.workoutTab);
  }

  Future<void> openMealFlow(WidgetTester tester) async {
    await openMealHome(tester);
    await tester.tap(find.text(l10n.aiMealGenerateButton));
    await pumpRoute(tester);
    expectScreenInTab(tester, MealPlanForm, AppRoutes.workoutTab);
  }

  Future<void> openWorkoutHome(WidgetTester tester) async {
    await tapTab(tester, 'Workout');
    await tester.tap(find.text(AppStrings.workoutTracker).first);
    await pumpRoute(tester);

    final generate = find.descendant(
      of: find.byType(PlanGeneratorWidget),
      matching: find.text(l10n.planGenerate),
    );
    await tester.ensureVisible(generate);
    await tester.pump();
    await tester.tap(generate);
    await pumpRoute(tester);

    expectScreenInTab(tester, HomePageWorkout, AppRoutes.workoutTab);
  }

  Future<void> openWorkoutFlow(WidgetTester tester) async {
    await openWorkoutHome(tester);
    await tester.tap(find.text(l10n.aiWorkoutGenerateButton));
    await pumpRoute(tester);
    expectScreenInTab(tester, WorkoutPlanForm, AppRoutes.workoutTab);
  }

  Future<void> openCaloriesFlow(WidgetTester tester) async {
    await tapTab(tester, 'Calories');
    await tester.tap(find.text(AppStrings.caloriesEstimation).first);
    await pumpRoute(tester);

    expectScreenInTab(tester, HomeViewNew, AppRoutes.caloriesTab);
  }

  Future<void> openBmiFlow(WidgetTester tester) async {
    final viewMore = find.text(AppStrings.viewMore);
    await tester.ensureVisible(viewMore);
    await tester.pump();
    await tester.tap(viewMore);
    await pumpRoute(tester);

    expectScreenInTab(tester, HomePageBmi, AppRoutes.homeTab);
    await tester.tap(find.text(AppStrings.calculate));
    await pumpRoute(tester);
    expectScreenInTab(tester, ResultPage, AppRoutes.homeTab);
  }

  testWidgets('meal flow opens in the Workout tab with the tab bar visible', (
    tester,
  ) async {
    await pumpApp(tester);
    await openMealFlow(tester);
  });

  testWidgets('meal saved requests opens in the Workout tab', (tester) async {
    await pumpApp(tester);
    await openMealHome(tester);

    await tester.tap(find.text(l10n.aiSavedRequestsButton));
    await pumpRoute(tester);

    expectScreenInTab(
        tester, SavedRequestsPage<MealPlan>, AppRoutes.workoutTab);
  });

  testWidgets('meal form keeps its entered age across a tab round trip', (
    tester,
  ) async {
    await pumpApp(tester);
    await openMealFlow(tester);

    final ageField = find
        .descendant(
          of: find.byType(MealPlanForm),
          matching: find.byType(TextFormField),
        )
        .first;
    await tester.enterText(ageField, '31');
    await tester.pump();

    await tapTab(tester, 'Home');
    await tapTab(tester, 'Workout');

    expectScreenInTab(tester, MealPlanForm, AppRoutes.workoutTab);
    expect(find.text('31'), findsOneWidget);
  });

  testWidgets('all three meal SelectView pushes land in the Workout tab', (
    tester,
  ) async {
    await pumpApp(tester);
    await openMealFlow(tester);

    await openSelectViewFrom(tester, MealPlanForm);
    expectPushedSelectViewInTab(tester, AppRoutes.workoutTab);
    AppRoutes.nestedKey(AppRoutes.workoutTab)?.currentState?.pop();
    await pumpRoute(tester);

    AppRoutes.navigateOnTab(AppRoutes.workoutTab, AppRoutes.mealPlanResult);
    await pumpRoute(tester);
    expectScreenInTab(tester, MealPlanResult, AppRoutes.workoutTab);
    await openSelectViewFrom(tester, MealPlanResult);
    expectPushedSelectViewInTab(tester, AppRoutes.workoutTab);
    AppRoutes.nestedKey(AppRoutes.workoutTab)?.currentState?.pop();
    await pumpRoute(tester);

    AppRoutes.navigateOnTab(AppRoutes.workoutTab, AppRoutes.mealSavedRequests);
    await pumpRoute(tester);
    expectScreenInTab(
        tester, SavedRequestsPage<MealPlan>, AppRoutes.workoutTab);
    await openSelectViewFrom(tester, SavedRequestsPage<MealPlan>);
    expectPushedSelectViewInTab(tester, AppRoutes.workoutTab);
  });

  testWidgets(
    'workout flow opens in the Workout tab with the tab bar visible',
    (tester) async {
      await pumpApp(tester);
      await openWorkoutFlow(tester);
    },
  );

  testWidgets('workout saved requests opens in the Workout tab', (
    tester,
  ) async {
    await pumpApp(tester);
    await openWorkoutHome(tester);

    await tester.tap(find.text(l10n.aiSavedRequestsButton));
    await pumpRoute(tester);

    expectScreenInTab(
      tester,
      SavedRequestsPage<WorkoutPlan>,
      AppRoutes.workoutTab,
    );
  });

  testWidgets('workout form keeps its entered age across a tab round trip', (
    tester,
  ) async {
    await pumpApp(tester);
    await openWorkoutFlow(tester);

    final ageField = find
        .descendant(
          of: find.byType(WorkoutPlanForm),
          matching: find.byType(TextFormField),
        )
        .first;
    await tester.enterText(ageField, '41');
    await tester.pump();

    await tapTab(tester, 'Home');
    await tapTab(tester, 'Workout');

    expectScreenInTab(tester, WorkoutPlanForm, AppRoutes.workoutTab);
    expect(find.text('41'), findsOneWidget);
  });

  testWidgets(
    'all three workout SelectView pushes land in the Workout tab',
    (tester) async {
      await pumpApp(tester);
      await openWorkoutFlow(tester);

      await openSelectViewFrom(tester, WorkoutPlanForm);
      expectPushedSelectViewInTab(tester, AppRoutes.workoutTab);
      AppRoutes.nestedKey(AppRoutes.workoutTab)?.currentState?.pop();
      await pumpRoute(tester);

      AppRoutes.navigateOnTab(
          AppRoutes.workoutTab, AppRoutes.workoutPlanResult);
      await pumpRoute(tester);
      expectScreenInTab(tester, WorkoutPlanResult, AppRoutes.workoutTab);
      await openSelectViewFrom(tester, WorkoutPlanResult);
      expectPushedSelectViewInTab(tester, AppRoutes.workoutTab);
      AppRoutes.nestedKey(AppRoutes.workoutTab)?.currentState?.pop();
      await pumpRoute(tester);

      AppRoutes.navigateOnTab(
        AppRoutes.workoutTab,
        AppRoutes.workoutSavedRequests,
      );
      await pumpRoute(tester);
      expectScreenInTab(
        tester,
        SavedRequestsPage<WorkoutPlan>,
        AppRoutes.workoutTab,
      );
      await openSelectViewFrom(tester, SavedRequestsPage<WorkoutPlan>);
      expectPushedSelectViewInTab(tester, AppRoutes.workoutTab);
    },
  );

  testWidgets(
    'calories flow opens in the Calories tab with the tab bar visible',
    (tester) async {
      await pumpApp(tester);
      await openCaloriesFlow(tester);

      await tester.tap(find.byIcon(Icons.list));
      await pumpRoute(tester);
      expectScreenInTab(tester, SavedRequestsView, AppRoutes.caloriesTab);
    },
  );

  testWidgets(
    'calories saved requests keep their scroll across a tab round trip',
    (tester) async {
      final container = await pumpApp(tester);
      container.read(nutritionProvider.notifier).setSavedRequests(
            List<NutritionModelNew>.generate(
              14,
              (index) => NutritionModelNew(
                title: 'Saved meal $index',
                description: 'Description $index',
                sugar: '1',
                protein: '2',
                fibers: '3',
                fats: '4',
              ),
            ),
          );

      await openCaloriesFlow(tester);
      await tester.tap(find.byIcon(Icons.list));
      await pumpRoute(tester);
      expectScreenInTab(tester, SavedRequestsView, AppRoutes.caloriesTab);

      final scrollable = find
          .descendant(
            of: find.byType(SavedRequestsView),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.drag(
        find.byType(SavedRequestsView),
        const Offset(0, -400),
      );
      await tester.pump();
      final before = tester.state<ScrollableState>(scrollable).position.pixels;
      expect(before, greaterThan(0));

      await tapTab(tester, 'Home');
      await tapTab(tester, 'Calories');

      expectScreenInTab(tester, SavedRequestsView, AppRoutes.caloriesTab);
      final after = tester.state<ScrollableState>(scrollable).position.pixels;
      expect(after, before);
    },
  );

  testWidgets(
    'both calories SelectView pushes land in the Calories tab',
    (tester) async {
      await pumpApp(tester);
      await openCaloriesFlow(tester);

      await tester.tap(find.byIcon(Icons.list));
      await pumpRoute(tester);
      await openSelectViewFrom(tester, SavedRequestsView);
      expectPushedSelectViewInTab(tester, AppRoutes.caloriesTab);
      AppRoutes.nestedKey(AppRoutes.caloriesTab)?.currentState?.pop();
      await pumpRoute(tester);
      AppRoutes.nestedKey(AppRoutes.caloriesTab)?.currentState?.pop();
      await pumpRoute(tester);

      AppRoutes.navigateOnTab(AppRoutes.caloriesTab, AppRoutes.nutritionView);
      await pumpRoute(tester);
      expectScreenInTab(tester, NutritionViewNew, AppRoutes.caloriesTab);
      await openSelectViewFrom(tester, NutritionViewNew);
      expectPushedSelectViewInTab(tester, AppRoutes.caloriesTab);
    },
  );

  testWidgets('BMI flow opens in the Home tab with the tab bar visible', (
    tester,
  ) async {
    await pumpApp(tester);
    await openBmiFlow(tester);
  });

  testWidgets(
    'BMI result keeps its state across a tab round trip',
    (tester) async {
      final container = await pumpApp(tester);
      await openBmiFlow(tester);

      final BmiState bmi = container.read(bmiProvider);
      final bmiBefore = bmi.bmi;
      final statusBefore = bmi.bmiStatus;
      final pageBefore = tester.element(find.byType(ResultPage));

      await tapTab(tester, 'Workout');
      await tapTab(tester, 'Home');

      expectScreenInTab(tester, ResultPage, AppRoutes.homeTab);
      expect(tester.element(find.byType(ResultPage)), same(pageBefore));
      expect(container.read(bmiProvider).bmi, bmiBefore);
      expect(container.read(bmiProvider).bmiStatus, statusBefore);
    },
  );

  testWidgets('the BMI SelectView push lands in the Home tab', (tester) async {
    await pumpApp(tester);
    await openBmiFlow(tester);

    await openSelectViewFrom(tester, ResultPage);
    expectPushedSelectViewInTab(tester, AppRoutes.homeTab);
  });

  testWidgets('water flow opens in the Home tab with the tab bar visible', (
    tester,
  ) async {
    await pumpApp(tester);

    final waterEntry = find.text(AppStrings.waterIntake);
    await tester.ensureVisible(waterEntry);
    await tester.pump();
    await tester.tap(waterEntry);
    await pumpRoute(tester);

    expectScreenInTab(tester, WaterTrackerView, AppRoutes.homeTab);
  });

  testWidgets('water intake keeps its value across a tab round trip', (
    tester,
  ) async {
    final container = await pumpApp(tester);

    final WaterController water = container.read(waterProvider.notifier);
    final initial = water.litersText;
    final waterEntry = find.text(AppStrings.waterIntake);
    await tester.ensureVisible(waterEntry);
    await tester.pump();
    await tester.tap(waterEntry);
    await pumpRoute(tester);
    expectScreenInTab(tester, WaterTrackerView, AppRoutes.homeTab);

    await tester.tap(find.text(l10n.waterAddGlass));
    await tester.pump();
    final changed = water.litersText;
    expect(changed, isNot(initial));

    await tapTab(tester, 'Workout');
    await tapTab(tester, 'Home');

    expectScreenInTab(tester, WaterTrackerView, AppRoutes.homeTab);
    expect(find.text(changed), findsWidgets);

    // The home water bar animates over 5 seconds on rebuild; let its
    // timer fire so the test does not end with a pending timer.
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('logout still lands on LoginView in the root navigator', (
    tester,
  ) async {
    await pumpApp(
      tester,
      overrides: [
        authenticationRepositoryProvider
            .overrideWithValue(_NoopAuthRepository()),
      ],
    );
    UserDataReset.cancelNotifications = () async {};

    await tapTab(tester, 'Profile');
    final logOut = find.text(l10n.logOut);
    await tester.ensureVisible(logOut);
    await tester.pump();
    await tester.tap(logOut);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text(l10n.ok));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(LoginView), findsOneWidget);
    expect(find.byType(MainTabView), findsNothing);
    expect(
      Navigator.of(tester.element(find.byType(LoginView))),
      same(AppRoutes.rootNavigatorKey.currentState),
    );
  });
}
