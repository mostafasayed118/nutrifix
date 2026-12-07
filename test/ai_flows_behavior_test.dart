import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/core/settings/ai_consent.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/river_meal/features/views/meal_plan_form.dart';
import 'package:nutrifix/river_meal/features/views/meal_plan_result.dart';
import 'package:nutrifix/river_workout/features/views/workout_plan_form.dart';
import 'package:nutrifix/river_workout/features/views/workout_plan_result.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/pump_app.dart';
import 'support/temp_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedAppStorage('ai_flows_behavior');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage().erase();
    AiConsent.resetCache();
    await AppStorage().write(AiConsent.storageKey, true);
    AiConsent.resetCache();
    registerAppDependencies();
  });

  tearDown(() {
    AiConsent.resetCache();
  });

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      MaterialApp(
        navigatorKey: AppRoutes.rootNavigatorKey,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        onGenerateRoute: AppRoutes.routeFor,
        home: screen,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
  }

  testWidgets('meal result has its own empty state after the copy fix', (
    tester,
  ) async {
    await pumpScreen(tester, const MealPlanResult());

    expect(find.text('No meal plan generated'), findsOneWidget);
  });

  testWidgets('workout result keeps the workout empty state', (tester) async {
    await pumpScreen(tester, const WorkoutPlanResult());

    expect(find.text('No workout plan generated'), findsOneWidget);
  });

  testWidgets('meal form validation uses the meal required-field wording', (
    tester,
  ) async {
    await pumpScreen(tester, const MealPlanForm());

    await tester.tap(find.text('Generate Meal Plan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Please Enter Age'), findsOneWidget);
  });

  testWidgets('workout form validation uses the workout required-field wording',
      (
    tester,
  ) async {
    await pumpScreen(tester, const WorkoutPlanForm());

    await tester.tap(find.text('Generate Workout Plan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Please enter Age'), findsOneWidget);
  });
}
