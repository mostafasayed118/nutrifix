// Regression guards for the G2 / G5 / G6 overflows reproduced on 2026-12-08.
//
// Each test pumps the exact viewport where the overflow was measured and fails
// on any layout exception, so a reintroduced overflow fails the build.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/meal_planner/food_info_details_view.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_store.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_view.dart';
import 'package:nutrifix/view/meal_planner/models/meal_catalog_item.dart';
import 'package:nutrifix/widget/meal_category_cell.dart';

import '../../support/pump_app.dart';
import '../../support/temp_storage.dart';

Widget _host({required Widget home}) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: home,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedAppStorage('overflow_g2_g5_g6');
  });

  setUp(() async {
    MealScheduleStore.instance.resetForTest();
    await AppStorage().erase();
  });
  tearDown(MealScheduleStore.instance.resetForTest);

  testWidgets('G2 Food Info at 1280x800 has no overflow', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      _host(
        home: const Scaffold(
          body: FoodInfoDetailsView(
            dObj: MealCatalogItem(),
            mObj: MealCatalogItem(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
  });

  testWidgets('G5 MealCategoryCell at 1280 width has no overflow',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      _host(
        home: Scaffold(
          body: SizedBox(
            height: 120,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (int i = 0; i < 4; i++)
                  MealCategoryCell(
                    index: i,
                    cObj: const MealCatalogItem(
                      image: 'assets/images/logo_1.png',
                      name: 'Category',
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('G6 Meal Schedule at 390 width has no overflow', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(MealScheduleStore.instance.load);

    await tester.pumpApp(
      _host(home: const MealScheduleView()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
  });
}
