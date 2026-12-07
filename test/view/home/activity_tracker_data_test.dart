import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/core/settings/manual_health_store.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/home/activity_tracker_view.dart';
import 'package:nutrifix/view/home/daily_target_store.dart';
import 'package:nutrifix/view/home/workout_trend.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_store.dart';

import '../../support/pump_app.dart';
import '../../support/temp_storage.dart';

Future<void> _addEntry({
  required int id,
  required DateTime date,
  bool done = false,
  String title = 'Workout',
  int? caloriesKcal,
  int? durationMinutes,
}) async {
  await WorkoutScheduleStore.instance.add(
    WorkoutScheduleEntry(
      id: id,
      date: date,
      hour: 8,
      minute: 0,
      title: title,
      done: done,
      caloriesKcal: caloriesKcal,
      durationMinutes: durationMinutes,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedAppStorage('activity_tracker_data');
  });

  setUp(() async {
    registerAppDependencies();
    WorkoutScheduleStore.instance.resetForTest();
    await AppStorage().erase();
    DailyTargetStore.resetForTest();
  });

  tearDown(() {
    WorkoutScheduleStore.instance.resetForTest();
    DailyTargetStore.resetForTest();
  });

  group('workout trend', () {
    test('counts the completed workouts of every day of the week', () async {
      final now = DateTime(2026, 10, 21, 12);
      await _addEntry(id: 1, date: DateTime(2026, 10, 21), done: true);
      await _addEntry(id: 2, date: DateTime(2026, 10, 21), done: true);
      await _addEntry(id: 3, date: DateTime(2026, 10, 20));

      final trend = buildWorkoutTrend(
        bucketCount: 7,
        daysPerBucket: 1,
        labelBuilder: (day) => '${day.day}',
        now: now,
      );

      expect(trend.usesCompletion, isTrue);
      expect(trend.values, <int>[0, 0, 0, 0, 0, 0, 2]);
      expect(trend.labels.last, '21');
      expect(trend.maxValue, 2);
      expect(trend.total, 2);
    });

    test('falls back to the scheduled entries when nothing is completed',
        () async {
      final now = DateTime(2026, 10, 21, 12);
      await _addEntry(id: 1, date: DateTime(2026, 10, 21));
      await _addEntry(id: 2, date: DateTime(2026, 10, 21));
      await _addEntry(id: 3, date: DateTime(2026, 10, 20));

      final trend = buildWorkoutTrend(
        bucketCount: 7,
        daysPerBucket: 1,
        labelBuilder: (day) => '${day.day}',
        now: now,
      );

      expect(trend.usesCompletion, isFalse);
      expect(trend.values, <int>[0, 0, 0, 0, 0, 1, 2]);
    });

    test('aggregates the monthly range into four weeks', () async {
      final now = DateTime(2026, 10, 21, 12);
      await _addEntry(id: 1, date: DateTime(2026, 10, 21), done: true);
      await _addEntry(id: 2, date: DateTime(2026, 10, 2), done: true);

      final trend = buildWorkoutTrend(
        bucketCount: 4,
        daysPerBucket: 7,
        labelBuilder: (day) => '${day.day}/${day.month}',
        now: now,
      );

      expect(trend.values.length, 4);
      expect(trend.values, <int>[0, 1, 0, 1]);
      expect(trend.bucketStarts.first, DateTime(2026, 9, 24));
      expect(trend.bucketStarts.last, DateTime(2026, 10, 15));
    });

    test('keeps every bucket start on a distinct civil day across the DST end',
        () {
      // Egypt turns daylight saving off at 2026-10-30 00:00, so 2026-10-29 is
      // 25 hours long. A seven-day window that ends after the switch must
      // still start one bucket per civil day instead of repeating a date.
      final trend = buildWorkoutTrend(
        bucketCount: 7,
        daysPerBucket: 1,
        labelBuilder: (day) => '${day.day}/${day.month}',
        now: DateTime(2026, 10, 30, 12),
      );

      final expected = <DateTime>[
        for (var day = 24; day <= 30; day++) DateTime(2026, 10, day),
      ];

      expect(trend.bucketStarts, expected);
      expect(
        trend.bucketStarts
            .map((day) => '${day.year}-${day.month}-${day.day}')
            .toSet()
            .length,
        trend.bucketStarts.length,
      );
      expect(
        trend.bucketStarts.every((day) => day.hour == 0 && day.minute == 0),
        isTrue,
      );
      expect(trend.labels.first, '24/10');
      expect(trend.labels.last, '30/10');
    });
  });

  group('daily target store', () {
    test('keeps a target per calendar day', () {
      final today = DateTime(2026, 10, 21);
      expect(DailyTargetStore.targetFor(today), DailyTargetStore.defaultTarget);

      DailyTargetStore.setTarget(today, 7);
      expect(DailyTargetStore.targetFor(today), 7);
      expect(
        DailyTargetStore.targetFor(DateTime(2026, 10, 22)),
        DailyTargetStore.defaultTarget,
      );
    });

    test('never stores a negative target', () {
      final today = DateTime(2026, 10, 21);
      DailyTargetStore.setTarget(today, -3);
      expect(DailyTargetStore.targetFor(today), 0);
    });
  });

  group('activity tracker view', () {
    testWidgets('plots the completed workouts of the last seven days', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.runAsync(
        () => _addEntry(id: 1, date: DateTime.now(), done: true),
      );
      await tester.runAsync(
        () => _addEntry(id: 2, date: DateTime.now(), done: true),
      );

      await tester.pumpApp(
        const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: [Locale('en'), Locale('ar')],
          home: ActivityTrackerView(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.takeException(), isNull);
      final chart = tester.widget<BarChart>(find.byType(BarChart));
      expect(chart.data.barGroups.length, 7);
      expect(chart.data.barGroups.last.barRods.first.toY, 2);
    });

    testWidgets('the range dropdown switches to the monthly aggregation', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.runAsync(
        () => _addEntry(id: 1, date: DateTime.now(), done: true),
      );

      await tester.pumpApp(
        const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: [Locale('en'), Locale('ar')],
          home: ActivityTrackerView(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(
        find.byWidgetPredicate((widget) => widget is DropdownButton),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text(AppStrings.monthly).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final chart = tester.widget<BarChart>(find.byType(BarChart));
      expect(chart.data.barGroups.length, 4);
    });

    testWidgets('monthly bar values match the seeded schedule entries per week',
        (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final now = DateTime.now();
      DateTime day(int daysAgo) =>
          DateTime(now.year, now.month, now.day - daysAgo);
      await tester.runAsync(() async {
        // Bucket 0 (days 22-28 back): one completed workout.
        await _addEntry(id: 1, date: day(21), done: true);
        // Bucket 1 (days 15-21 back): two completed workouts.
        await _addEntry(id: 2, date: day(20), done: true);
        await _addEntry(id: 3, date: day(14), done: true);
        // Bucket 2 (days 8-14 back): one completed workout.
        await _addEntry(id: 4, date: day(7), done: true);
        // Bucket 3 (last 7 days): three completed workouts.
        await _addEntry(id: 5, date: day(0), done: true);
        await _addEntry(id: 6, date: day(1), done: true);
        await _addEntry(id: 7, date: day(2), done: true);
      });

      await tester.pumpApp(
        const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: [Locale('en'), Locale('ar')],
          home: ActivityTrackerView(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(
        find.byWidgetPredicate((widget) => widget is DropdownButton),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text(AppStrings.monthly).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      final chart = tester.widget<BarChart>(find.byType(BarChart));
      final values =
          chart.data.barGroups.map((group) => group.barRods.first.toY).toList();
      // Oldest week first; each value is the completed count of the entries
      // seeded above, so the bars cannot be fixed sample data.
      expect(values, <double>[1, 2, 1, 3]);
    });

    testWidgets('latest workout rows show stored metrics or placeholders', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = DateTime(now.year, now.month, now.day - 1);
      await tester.runAsync(() async {
        await _addEntry(
          id: 1,
          date: today,
          done: true,
          title: 'Measured Ride',
          caloriesKcal: 210,
          durationMinutes: 32,
        );
        await _addEntry(
          id: 2,
          date: yesterday,
          done: true,
          title: 'Unmeasured Yoga',
        );
      });

      await tester.pumpApp(
        const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: [Locale('en'), Locale('ar')],
          home: ActivityTrackerView(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.takeException(), isNull);
      expect(find.text('Measured Ride'), findsOneWidget);
      expect(find.text('Unmeasured Yoga'), findsOneWidget);
      expect(find.text('210 kCal | 32 minutes'), findsOneWidget);
      expect(find.text('-- | -- minutes'), findsOneWidget);
      expect(find.textContaining('kCal'), findsOneWidget);
      expect(find.textContaining('mins ago'), findsNWidgets(2));
    });

    testWidgets('the add target button stores the daily target', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpApp(
        const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: [Locale('en'), Locale('ar')],
          home: ActivityTrackerView(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(AlertDialog), findsOneWidget);

      await tester.enterText(find.byType(TextField), '6');
      await tester.tap(find.text(AppStrings.ok));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(DailyTargetStore.targetFor(DateTime.now()), 6);
      expect(find.text('${AppStrings.todayTarget}: 6'), findsOneWidget);
    });

    testWidgets('foot steps come from the manual health store', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.runAsync(
        () => ManualHealthStore().saveSteps(4321, DateTime.now()),
      );

      await tester.pumpApp(
        const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: [Locale('en'), Locale('ar')],
          home: ActivityTrackerView(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.takeException(), isNull);
      expect(find.text('4321'), findsOneWidget);
    });

    testWidgets('the range dropdown shows the selected range', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpApp(
        const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: [Locale('en'), Locale('ar')],
          home: ActivityTrackerView(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      DropdownButton<String> dropdown() =>
          tester.widget<DropdownButton<String>>(
            find.byType(DropdownButton<String>),
          );
      expect(dropdown().value, AppStrings.weekly);

      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.monthly).last);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(dropdown().value, AppStrings.monthly);
    });
  });
}
