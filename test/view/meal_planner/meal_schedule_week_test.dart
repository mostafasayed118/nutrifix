import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/meal_planner/meal_schedule_store.dart';
import 'package:fitness_workout_app_1/view/meal_planner/meal_schedule_view.dart';
import 'package:fitness_workout_app_1/view/meal_planner/models/meal_schedule_entry.dart';
import 'package:fitness_workout_app_1/widget/week_date_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../support/temp_storage.dart';

const String _cellKeyPrefix = 'week-day-';

DateTime _dateFromCellKey(String value) {
  final parts = value.substring(_cellKeyPrefix.length).split('-');
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

List<DateTime> _renderedDays(WidgetTester tester) {
  return tester
      .widgetList<Semantics>(find.byType(Semantics))
      .map((widget) => widget.key)
      .whereType<ValueKey<String>>()
      .map((key) => key.value)
      .where((value) => value.startsWith(_cellKeyPrefix))
      .map(_dateFromCellKey)
      .toList();
}

Widget _app() {
  return const GetMaterialApp(
    locale: Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: [Locale('en'), Locale('ar')],
    home: MealScheduleView(),
  );
}

Future<void> _pumpMealSchedule(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(_app());
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedGetStorage('meal_schedule_week');
  });

  setUp(() async {
    MealScheduleStore.resetForTest();
    await GetStorage().erase();
  });

  tearDown(MealScheduleStore.resetForTest);

  testWidgets('the week strip renders the Sunday-first week of today',
      (tester) async {
    Get.reset();
    await tester.runAsync(MealScheduleStore.load);

    await _pumpMealSchedule(tester);

    expect(tester.takeException(), isNull);

    final strip = tester.widget<WeekDateStrip>(find.byType(WeekDateStrip));
    expect(strip.weekStartsOn, DateTime.sunday);
    expect(
      strip.today,
      isNull,
      reason: 'runtime default is DateTime.now(), never a fixed date',
    );

    final days = _renderedDays(tester);
    expect(days, hasLength(DateTime.daysPerWeek));
    expect(days.first.weekday, DateTime.sunday);
    expect(days.last.weekday, DateTime.saturday);
    for (var index = 1; index < days.length; index++) {
      final previous = days[index - 1];
      expect(
        days[index],
        DateTime(previous.year, previous.month, previous.day + 1),
        reason: 'consecutive civil days from Sunday to Saturday',
      );
    }
  });

  testWidgets('the list below the strip keeps loading today\'s entries',
      (tester) async {
    Get.reset();
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);

    await tester.runAsync(() async {
      await MealScheduleStore.add(
        MealScheduleEntry(
          id: 1,
          date: now,
          mealType: 'Breakfast',
          foodName: 'Today Oats',
          calories: 250,
        ),
      );
      await MealScheduleStore.add(
        MealScheduleEntry(
          id: 2,
          date: yesterday,
          mealType: 'Lunch',
          foodName: 'Yesterday Rice',
          calories: 400,
        ),
      );
    });

    await _pumpMealSchedule(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Today Oats'), findsOneWidget);
    expect(find.text('Yesterday Rice'), findsNothing);
    expect(find.text('1 Items | 250 calories'), findsOneWidget);
    expect(find.text('Today Meal Nutrition'), findsOneWidget);
  });
}
