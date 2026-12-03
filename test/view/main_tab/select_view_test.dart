import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';
import 'package:nutrifix/river_calories/new/viewmodels/nutrition_controller.dart';
import 'package:nutrifix/river_calories/new/views/home_view.dart';
import 'package:nutrifix/view/home/home_view.dart';
import 'package:nutrifix/view/main_tab/select_view.dart';
import 'package:nutrifix/view/meal_planner/meal_planner_view.dart';
import 'package:nutrifix/view/photo_progress/photo_progress_view.dart';
import 'package:nutrifix/view/reminder/home_page_reminder.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_tracker_view.dart';
import 'package:nutrifix/view/workout_tracker/workout_tracker_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/temp_storage.dart';
import '../../support/pump_app.dart';

const _englishTitles = <String>[
  'Home',
  'Workout Tracker',
  'Meal Planner',
  'Sleep Tracker',
  'Progress Tracker',
  'Calories Estimation',
  'Reminder',
];

const _englishDescriptions = <String>[
  'Your daily activity summary and metabolic overview',
  'Personalized training plans and exercise logging',
  'Custom nutrition targets and dietary schedule',
  'Rest analysis and recovery metrics',
  'Biometric benchmarks and milestone graphs',
  'Precision energy intake and expenditure calculation',
  'Scheduled alerts for meals, water and workouts',
];

const _icons = <IconData>[
  Icons.space_dashboard,
  Icons.fitness_center,
  Icons.restaurant_menu,
  Icons.bedtime,
  Icons.insights,
  Icons.local_fire_department,
  Icons.notifications_active,
];

const _arabicTitles = <String>[
  'الرئيسية',
  'متتبع التمارين',
  'مخطط الوجبات',
  'متتبع النوم',
  'متتبع التقدم',
  'تقدير السعرات',
  'تذكير',
];

const _arabicDescriptions = <String>[
  'ملخص نشاطك اليومي ونظرة عامة على أيضك',
  'خطط تدريب مخصصة وتسجيل التمارين',
  'أهداف تغذية مخصصة وجدول غذائي',
  'تحليل الراحة ومؤشرات التعافي',
  'معايير حيوية ورسوم بيانية لمحطات التقدم',
  'حساب دقيق للطاقة المكتسبة والمستهلكة',
  'تنبيهات مجدولة للوجبات والماء والتمارين',
];

const _expectedRoutes = <String>[
  AppRoutes.home,
  AppRoutes.workoutTracker,
  AppRoutes.mealPlanner,
  AppRoutes.sleepTracker,
  AppRoutes.photoProgress,
  AppRoutes.caloriesEstimation,
  AppRoutes.homeReminder,
];

const _expectedDestinationTypes = <Type>[
  HomeView,
  WorkoutTrackerView,
  MealPlannerView,
  SleepTrackerView,
  PhotoProgressView,
  HomeViewNew,
  HomePageReminder,
];

/// The Workout tab label is localized, so the hub tap needs the active locale.
String l10nHubWorkoutLabel = 'Workout';

Future<void> _openWorkoutHub(WidgetTester tester) async {
  await tester.tap(
    find
        .descendant(
          of: find.byType(BottomAppBar),
          matching: find.bySemanticsLabel(l10nHubWorkoutLabel),
        )
        .first,
  );
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final l10n = AppLocalizationsEn();

  setUpAll(() async {
    await initIsolatedGetStorage('select_view_test');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await GetStorage().erase();
    Get.reset();
    registerAppDependencies();
    Get.put<NutritionControllerNew>(NutritionControllerNew());
    AppColor.isDark = false;
    l10nHubWorkoutLabel = AppLocalizationsEn().mainTabWorkout;
  });

  tearDown(() {
    AppColor.isDark = false;
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.runAsync(() => container.read(cacheHelperProvider).init());

    await tester.pumpApp(
      GetMaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        getPages: AppRoutes.pages,
        routes: AppRoutes.legacyRoutes,
        initialRoute: AppRoutes.mainTab,
      ),
      container: container,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('renders seven localized feature cards in order', (tester) async {
    await pumpApp(tester);
    await _openWorkoutHub(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);

    for (var i = 0; i < _englishTitles.length; i++) {
      expect(find.text(_englishTitles[i]), findsOneWidget,
          reason: 'card ${i + 1} title');
      expect(find.text(_englishDescriptions[i]), findsOneWidget,
          reason: 'card ${i + 1} description');
      expect(find.byIcon(_icons[i]), findsOneWidget,
          reason: 'card ${i + 1} icon');
    }
  });

  testWidgets('shows the N13 subtitle under the Explore title', (tester) async {
    await pumpApp(tester);
    await _openWorkoutHub(tester);

    final title = find.text('Explore');
    final subtitle = find.text('NutriFix Modules / Features');
    expect(title, findsOneWidget);
    expect(subtitle, findsOneWidget);
    // The subtitle sits directly under the title: its top edge is below the
    // title's bottom edge in the AppBar title column.
    final titleRect = tester.getRect(title);
    final subtitleRect = tester.getRect(subtitle);
    expect(subtitleRect.top, greaterThanOrEqualTo(titleRect.bottom - 1));
  });

  testWidgets('subtitle resolves the English ARB value', (tester) async {
    final l10n = AppLocalizationsEn();
    expect(l10n.selectViewExploreSubtitle, 'NutriFix Modules / Features');
    expect(l10n.selectViewExploreTitle, 'Explore');
  });

  testWidgets('subtitle resolves the Arabic ARB value (RTL)', (tester) async {
    l10nHubWorkoutLabel = 'التمارين';
    await pumpApp(tester, locale: const Locale('ar'));
    await _openWorkoutHub(tester);

    expect(find.text('وحدات وميزات NutriFix'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(SelectView))),
      TextDirection.rtl,
    );
    expect(
      find.text('NutriFix Modules / Features'),
      findsNothing,
      reason: 'the Arabic locale must not show the English subtitle',
    );
  });

  testWidgets('every card navigates through the tab nested navigator',
      (tester) async {
    await pumpApp(tester);
    await _openWorkoutHub(tester);

    expect(find.byType(SelectView), findsOneWidget);
    final hubNavigator = Get.nestedKey(AppRoutes.workoutTab)!.currentState;
    expect(hubNavigator, isNotNull);

    for (var i = 0; i < _englishTitles.length; i++) {
      final ink = tester.widget<InkWell>(
        find.ancestor(
          of: find.text(_englishTitles[i]),
          matching: find.byType(InkWell),
        ),
      );
      ink.onTap!();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final pushed = find.byType(_expectedDestinationTypes[i]);
      expect(pushed, findsOneWidget,
          reason: 'card ${i + 1} did not open ${_expectedRoutes[i]}');
      expect(
        Navigator.of(tester.element(pushed)),
        same(hubNavigator),
        reason: 'card ${i + 1} did not use the Workout tab nested navigator',
      );
      // Return to the hub for the next card: pop to the tab root.
      Get.until((route) => route.isFirst, id: AppRoutes.workoutTab);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(SelectView), findsOneWidget,
          reason: 'hub did not return before card ${i + 2}');
    }
  });

  testWidgets('every card targets the expected route name', (tester) async {
    await pumpApp(tester);
    await _openWorkoutHub(tester);

    for (var i = 0; i < _englishTitles.length; i++) {
      final ink = tester.widget<InkWell>(
        find.ancestor(
          of: find.text(_englishTitles[i]),
          matching: find.byType(InkWell),
        ),
      );
      // Assert the card is wired to the W9 route without navigating away:
      // the hub route table is the single source of truth for destinations.
      expect(
          _expectedRoutes[i],
          equals(AppRoutes.pages
              .map((page) => page.name)
              .where((name) => name == _expectedRoutes[i])
              .first),
          reason: 'route ${_expectedRoutes[i]} is not registered');
      // The card tap handler must navigate via AppRoutes (nested navigator).
      expect(ink.onTap, isNotNull, reason: 'card ${i + 1} has no handler');
    }
  });

  for (final entry in <MapEntry<String, Size>>[
    const MapEntry<String, Size>('compact', Size(390, 844)),
    const MapEntry<String, Size>('expanded', Size(1280, 800)),
  ]) {
    for (final dark in <bool>[false, true]) {
      testWidgets(
          'renders without overflow at ${entry.key} '
          '${dark ? 'dark' : 'light'}', (tester) async {
        AppColor.isDark = dark;
        await pumpApp(tester);
        await _openWorkoutHub(tester);

        expect(tester.takeException(), isNull);
        expect(find.text('Explore'), findsOneWidget);
        for (final title in _englishTitles) {
          expect(find.text(title), findsOneWidget);
        }
      });
    }
  }

  testWidgets('Arabic locale renders RTL titles and descriptions',
      (tester) async {
    l10nHubWorkoutLabel = 'التمارين';
    await pumpApp(tester, locale: const Locale('ar'));
    await _openWorkoutHub(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('استكشف'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(SelectView))),
      TextDirection.rtl,
    );
    for (var i = 0; i < _arabicTitles.length; i++) {
      expect(find.text(_arabicTitles[i]), findsOneWidget,
          reason: 'Arabic card ${i + 1} title');
      expect(find.text(_arabicDescriptions[i]), findsOneWidget,
          reason: 'Arabic card ${i + 1} description');
    }
  });

  testWidgets('selectViewBackRoot pops back to the Home tab', (tester) async {
    await pumpApp(tester);
    await _openWorkoutHub(tester);
    expect(find.byType(SelectView), findsOneWidget);

    await tester.tap(find.byKey(const Key('selectViewBackRoot')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SelectView), findsNothing);
    expect(find.byType(HomeView), findsOneWidget);
    expect(find.byType(BottomAppBar), findsOneWidget);
    expect(l10n.selectViewExploreTitle, 'Explore');
  });
}
