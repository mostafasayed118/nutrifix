import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_store.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_view.dart';
import 'package:nutrifix/view/meal_planner/models/meal_schedule_entry.dart';
import 'package:nutrifix/widget/week_date_strip.dart';

import '../../support/pump_app.dart';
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
  return const MaterialApp(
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

  await tester.pumpApp(_app());
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedAppStorage('meal_schedule_week');
  });

  setUp(() async {
    MealScheduleStore.instance.resetForTest();
    await AppStorage().erase();
  });

  tearDown(MealScheduleStore.instance.resetForTest);

  testWidgets('the week strip renders the Sunday-first week of today',
      (tester) async {
    await tester.runAsync(MealScheduleStore.instance.load);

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
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);

    await tester.runAsync(() async {
      await MealScheduleStore.instance.add(
        MealScheduleEntry(
          id: 1,
          date: now,
          mealType: 'Breakfast',
          foodName: 'Today Oats',
          calories: 250,
        ),
      );
      await MealScheduleStore.instance.add(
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

  testWidgets('tapping another day loads that day\'s entries', (tester) async {
    final now = DateTime.now();
    // Another day inside the Sunday-first week the strip renders (never
    // "yesterday": on a Sunday that falls in the previous week).
    final sunday = DateTime(
      now.year,
      now.month,
      now.day - (now.weekday % DateTime.daysPerWeek),
    );
    var otherDay = sunday;
    while (DateUtils.isSameDay(otherDay, now)) {
      otherDay = DateTime(otherDay.year, otherDay.month, otherDay.day + 1);
    }

    await tester.runAsync(() async {
      await MealScheduleStore.instance.add(
        MealScheduleEntry(
          id: 1,
          date: now,
          mealType: 'Breakfast',
          foodName: 'Today Oats',
          calories: 250,
        ),
      );
      await MealScheduleStore.instance.add(
        MealScheduleEntry(
          id: 2,
          date: otherDay,
          mealType: 'Lunch',
          foodName: 'Other Day Rice',
          calories: 400,
        ),
      );
    });

    await _pumpMealSchedule(tester);

    expect(find.text('Today Oats'), findsOneWidget);
    expect(find.text('Other Day Rice'), findsNothing);

    final cellKey = ValueKey<String>(
      'week-day-${otherDay.year}-${otherDay.month}-${otherDay.day}',
    );
    await tester.ensureVisible(find.byKey(cellKey));
    await tester.tap(find.byKey(cellKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.text('Other Day Rice'), findsOneWidget);
    expect(find.text('Today Oats'), findsNothing);
    expect(find.text('1 Items | 400 calories'), findsOneWidget);
  });
}
