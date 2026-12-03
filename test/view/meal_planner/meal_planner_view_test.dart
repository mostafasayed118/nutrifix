import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/meal_planner/meal_planner_view.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import '../../support/pump_app.dart';

void main() {
  testWidgets('renders the planner title and honest empty nutrition state', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Get.reset();

    await tester.pumpApp(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: MealPlannerView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.text('Meal Planner'), findsOneWidget);
    expect(find.text('No meals planned for today'), findsOneWidget);
    expect(find.text('Meal Nutrition'), findsOneWidget);
    expect(find.text('No nutrition data yet'), findsOneWidget);
    expect(find.byType(LineChart), findsNothing);
    expect(find.text('120+ Foods'), findsNothing);
    expect(find.text('130+ Foods'), findsNothing);
    expect(find.text('4+ Foods'), findsNWidgets(2));
  });

  testWidgets('renders the planner title in Arabic', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Get.reset();

    await tester.pumpApp(
      const GetMaterialApp(
        locale: Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: MealPlannerView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.text('مخطط الوجبات'), findsOneWidget);
    expect(find.text('لا توجد وجبات مجدولة اليوم'), findsOneWidget);
    expect(find.text('لا توجد بيانات تغذية بعد'), findsOneWidget);
    expect(find.text('4+ أطعمة'), findsNWidgets(2));
  });
}
