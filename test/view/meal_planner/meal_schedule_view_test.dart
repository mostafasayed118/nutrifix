import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/meal_planner/meal_schedule_store.dart';
import 'package:fitness_workout_app_1/view/meal_planner/meal_schedule_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../support/temp_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedGetStorage('meal_schedule_view');
  });

  setUp(() async {
    MealScheduleStore.resetForTest();
    await GetStorage().erase();
  });
  tearDown(MealScheduleStore.resetForTest);

  testWidgets('renders empty sections when the store has no entries',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Get.reset();
    await tester.runAsync(MealScheduleStore.load);

    await tester.pumpWidget(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: MealScheduleView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.text('Meal  Schedule'), findsOneWidget);
    expect(find.text('0 Items | 0 calories'), findsNWidgets(4));
    expect(find.text('No meals added yet'), findsNWidgets(4));
    expect(find.text('Today Meal Nutrition'), findsOneWidget);
  });
}
