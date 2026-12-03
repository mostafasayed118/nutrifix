import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/core/settings/ai_consent.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';
import 'package:nutrifix/river_calories/new/viewmodels/nutrition_controller.dart';
import 'package:nutrifix/view/calorie_estimation/cam_nav.dart';
import 'package:nutrifix/view/main_tab/main_tab_view.dart';
import 'package:nutrifix/view/main_tab/select_view.dart';
import 'package:nutrifix/widget/normal_button.dart';
import 'package:nutrifix/widget/tab_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/temp_storage.dart';
import '../../support/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final l10n = AppLocalizationsEn();

  setUpAll(() async {
    await initIsolatedGetStorage('tab_and_hub');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await GetStorage().erase();
    Get.reset();
    AiConsent.resetCache();
  });

  tearDown(() {
    MainTabViewState.onExitOverride = null;
  });

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    registerAppDependencies();
    Get.put<NutritionControllerNew>(NutritionControllerNew());

    await tester.pumpApp(
      GetMaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        getPages: AppRoutes.pages,
        routes: AppRoutes.legacyRoutes,
        initialRoute: AppRoutes.mainTab,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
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

  List<String> hubLabels(WidgetTester tester, Type root) {
    // Since W1 the hub is a grid of feature cards, not NormalButtons, so read
    // the card titles. Each card renders a bold title above a gray
    // description; filtering by the title style keeps descriptions out.
    final texts = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(root),
            matching: find.byType(Text),
          ),
        )
        .where(
          (text) =>
              text.style?.fontWeight == FontWeight.w700 &&
              text.style?.fontSize == 16,
        )
        .map((text) => text.data ?? '')
        .toList();
    if (texts.isNotEmpty) return texts;
    return tester
        .widgetList<NormalButton>(
          find.descendant(
            of: find.byType(root),
            matching: find.byType(NormalButton),
          ),
        )
        .map((button) => button.text)
        .toList();
  }

  testWidgets(
      'bottom bar shows four tabs in Home, Workout, Calories, '
      'Profile order', (tester) async {
    await pumpApp(tester);

    final tabs = find.descendant(
      of: find.byType(BottomAppBar),
      matching: find.byType(TabButton),
    );
    expect(tabs, findsNWidgets(4));

    final labels =
        tester.widgetList<TabButton>(tabs).map((t) => t.label).toList();
    expect(
      labels,
      <String>[l10n.home, l10n.mainTabWorkout, l10n.calories, l10n.profile],
    );
    expect(labels, <String>['Home', 'Workout', 'Calories', 'Profile']);
    expect(AppRoutes.tabOrder, <int>[
      AppRoutes.homeTab,
      AppRoutes.workoutTab,
      AppRoutes.caloriesTab,
      AppRoutes.profileTab,
    ]);
  });

  testWidgets('Workout root hub lists all seven SelectView destinations', (
    tester,
  ) async {
    await pumpApp(tester);
    await tapTab(tester, 'Workout');

    expect(find.byType(SelectView), findsOneWidget);
    expect(
      hubLabels(tester, SelectView),
      <String>[
        AppStrings.home,
        AppStrings.workoutTracker,
        AppStrings.mealPlanner,
        AppStrings.sleepTracker,
        AppStrings.progressTracker,
        AppStrings.caloriesEstimation,
        AppStrings.reminder,
      ],
    );
    expect(
      hubLabels(tester, SelectView),
      <String>[
        'Home',
        'Workout Tracker',
        'Meal Planner',
        'Sleep Tracker',
        'Progress Tracker',
        'Calories Estimation',
        'Reminder',
      ],
    );
  });

  testWidgets(
      'Calories root hub offers only Progress Tracker and '
      'Calories Estimation', (tester) async {
    await pumpApp(tester);
    await tapTab(tester, 'Calories');

    expect(find.byType(CameraNavView), findsOneWidget);
    expect(
      hubLabels(tester, CameraNavView),
      <String>[AppStrings.progressTracker, AppStrings.caloriesEstimation],
    );
    expect(
      hubLabels(tester, CameraNavView),
      <String>['Progress Tracker', 'Calories Estimation'],
    );
  });
}
