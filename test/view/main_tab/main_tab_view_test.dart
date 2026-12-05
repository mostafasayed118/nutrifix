import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/calorie_estimation/cam_nav.dart';
import 'package:nutrifix/view/home/home_view.dart';
import 'package:nutrifix/view/main_tab/main_tab_view.dart';
import 'package:nutrifix/view/main_tab/select_view.dart';
import 'package:nutrifix/view/meal_planner/meal_planner_view.dart';
import 'package:nutrifix/view/on_boarding/on_boarding_view.dart';
import 'package:nutrifix/view/on_boarding/splash_view.dart';
import 'package:nutrifix/view/on_boarding/started_view.dart';
import 'package:nutrifix/view/reminder/home_page_reminder.dart';
import 'package:nutrifix/view/reminder/new_entry/new_entry_page.dart';
import 'package:nutrifix/view/reminder/success_screen/success_screen.dart';
import 'package:nutrifix/view/workout_tracker/workout_tracker_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/temp_storage.dart';
import '../../support/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedAppStorage('main_tab_view');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage().erase();
  });

  tearDown(() {
    MainTabViewState.onExitOverride = null;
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

  Finder assetIcon(String asset) {
    return find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName == asset,
    );
  }

  testWidgets('Home scroll offset survives switching tabs and back', (
    tester,
  ) async {
    await pumpApp(tester);

    final homeScroll = find
        .descendant(
          of: find.byType(HomeView),
          matching: find.byType(SingleChildScrollView),
        )
        .first;
    final scrollable = find
        .descendant(of: homeScroll, matching: find.byType(Scrollable))
        .first;
    await tester.drag(homeScroll, const Offset(0, -300));
    await tester.pump();
    final before = tester.state<ScrollableState>(scrollable).position.pixels;
    expect(before, greaterThan(0));

    await tapTab(tester, 'Workout');
    await tapTab(tester, 'Home');

    final after = tester.state<ScrollableState>(scrollable).position.pixels;
    expect(after, before);
  });

  testWidgets('Meal Planner stays open with its filter across tab switches', (
    tester,
  ) async {
    await pumpApp(tester);

    await tapTab(tester, 'Workout');
    await tester.tap(find.text('Meal Planner'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(MealPlannerView), findsOneWidget);
    expect(find.byType(BottomAppBar), findsOneWidget);

    await tester.tap(
      find.byWidgetPredicate((widget) => widget is DropdownButton<String>),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Breakfast').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Breakfast'), findsWidgets);

    await tapTab(tester, 'Home');
    await tapTab(tester, 'Workout');

    expect(find.byType(MealPlannerView), findsOneWidget);
    expect(find.text('Breakfast'), findsWidgets);
    expect(find.byType(BottomAppBar), findsOneWidget);
  });

  testWidgets('a second pushed destination keeps its scroll across tabs', (
    tester,
  ) async {
    await pumpApp(tester);

    await tapTab(tester, 'Workout');
    await tester.tap(find.text('Workout Tracker'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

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

    await tapTab(tester, 'Home');
    await tapTab(tester, 'Workout');

    expect(find.byType(WorkoutTrackerView), findsOneWidget);
    final after = tester.state<ScrollableState>(scrollable).position.pixels;
    expect(after, before);
  });

  testWidgets('SelectView back on the Workout tab goes to Home', (
    tester,
  ) async {
    await pumpApp(tester);
    await tapTab(tester, 'Workout');
    expect(find.byType(SelectView), findsOneWidget);

    await tester.tap(find.byKey(const Key('selectViewBackRoot')));
    await tester.pump();

    expect(find.byType(MainTabView), findsOneWidget);
    expect(find.byType(HomeView), findsOneWidget);
  });

  testWidgets('SelectView pushed from Profile pops back to Profile', (
    tester,
  ) async {
    await pumpApp(tester);
    await tapTab(tester, 'Profile');

    await tester.tap(assetIcon(AppAssets.twoDotsIcon).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(SelectView), findsOneWidget);

    await tester.tap(find.byKey(const Key('selectViewBackPushed')));
    await tester.pumpAndSettle();

    expect(find.byType(SelectView), findsNothing);
    expect(find.text('Account'), findsOneWidget);
    expect(find.byType(MainTabView), findsOneWidget);
  });

  testWidgets('CameraNavView back on the Calories tab goes to Home', (
    tester,
  ) async {
    await pumpApp(tester);
    await tapTab(tester, 'Calories');
    expect(find.byType(CameraNavView), findsOneWidget);

    await tester.tap(find.byKey(const Key('cameraNavBackRoot')));
    await tester.pump();

    expect(find.byType(MainTabView), findsOneWidget);
    expect(find.byType(HomeView), findsOneWidget);
  });

  testWidgets('system back pops a pushed destination and then goes Home', (
    tester,
  ) async {
    await pumpApp(tester);
    await tapTab(tester, 'Workout');
    await tester.tap(find.text('Meal Planner'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(MealPlannerView), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(MealPlannerView), findsNothing);
    expect(find.byType(SelectView), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byType(HomeView), findsOneWidget);
  });

  testWidgets('system back on the Home root uses the exit path', (
    tester,
  ) async {
    await pumpApp(tester);
    var exited = false;
    MainTabViewState.onExitOverride = () => exited = true;

    await tester.binding.handlePopRoute();
    await tester.pump();

    expect(exited, isTrue);
    expect(find.byType(MainTabView), findsOneWidget);
  });

  testWidgets('a legacy route name still opens its original screen', (
    tester,
  ) async {
    await pumpApp(tester);

    AppRoutes.rootNavigatorKey.currentState!.pushNamed('started');
    await tester.pumpAndSettle();

    expect(find.byType(StartedView), findsOneWidget);
  });

  test('the seven original route names keep their exact destinations', () {
    const expected = <String, Type>{
      'splash': SplashScreen,
      'onBoarding': OnBoardingView,
      'started': StartedView,
      'home': HomeView,
      'newEntry': NewEntryPage,
      'success': SuccessScreen,
      'homeReminder': HomePageReminder,
    };

    expect(AppRoutes.legacyRoutes.keys.toSet(), expected.keys.toSet());
    for (final entry in expected.entries) {
      final page = AppRoutes.pageFor(entry.key);
      expect(page, isNotNull, reason: entry.key);
      expect(page!.name, AppRoutes.legacyAliases[entry.key], reason: entry.key);
      expect(
        page.builder(RouteSettings(name: entry.key)).runtimeType,
        entry.value,
        reason: entry.key,
      );
    }
  });

  test('every central route name resolves and unknown names do not', () {
    expect(
      AppRoutes.pages.map((page) => page.name).toSet().length,
      AppRoutes.pages.length,
      reason: 'duplicate route name in the central table',
    );

    for (final page in AppRoutes.pages) {
      final route = AppRoutes.routeFor(RouteSettings(name: page.name));
      expect(route, isNotNull, reason: page.name);
      expect(route!.settings.name, page.name);
    }

    expect(AppRoutes.routeFor(const RouteSettings(name: '/missing')), isNull);
    expect(AppRoutes.pageFor('/missing'), isNull);
  });

  test('tab routes fall back to the tab root only for the initial route', () {
    for (final tabId in AppRoutes.tabOrder) {
      final initial = AppRoutes.routeForTab(
        const RouteSettings(name: Navigator.defaultRouteName),
        tabId,
      );
      expect(initial, isNotNull, reason: 'tab $tabId initial route');
      expect(initial!.settings.name, Navigator.defaultRouteName);
    }

    expect(
      AppRoutes.routeForTab(
        const RouteSettings(name: '/missing'),
        AppRoutes.homeTab,
      ),
      isNull,
    );
  });

  test('argument screens are not in the route table', () {
    // AddSchedule, WorkoutDetail, ExercisesStepDetails, MealFoodDetails,
    // FoodInfoDetails, SleepAddAlarm and MedicineDetails are reached
    // through direct constructors. Their old table entries force-cast
    // RouteSettings.arguments and no call site ever pushed them.
    for (final name in const [
      '/addSchedule',
      '/workoutDetail',
      '/exercisesStepDetails',
      '/mealFoodDetails',
      '/foodInfoDetails',
      '/sleepAddAlarm',
      '/medicineDetails',
    ]) {
      expect(AppRoutes.pageFor(name), isNull, reason: name);
      expect(
        AppRoutes.routeFor(RouteSettings(name: name)),
        isNull,
        reason: name,
      );
    }
  });
}
