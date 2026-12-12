import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_store.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_view.dart';

import '../../support/pump_app.dart';
import '../../support/temp_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedAppStorage('meal_schedule_view');
  });

  setUp(() async {
    MealScheduleStore.instance.resetForTest();
    await AppStorage().erase();
  });
  tearDown(MealScheduleStore.instance.resetForTest);

  testWidgets('renders empty sections when the store has no entries',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(MealScheduleStore.instance.load);

    await tester.pumpApp(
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
    expect(find.text('Meal Schedule'), findsOneWidget);
    expect(find.text('0 Items | 0 calories'), findsNWidgets(4));
    expect(find.text('No meals added yet'), findsNWidgets(4));
    expect(find.text('Today Meal Nutrition'), findsOneWidget);
  });
}
