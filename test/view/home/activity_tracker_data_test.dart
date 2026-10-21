import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/home/activity_tracker_view.dart';
import 'package:fitness_workout_app_1/view/home/daily_target_store.dart';
import 'package:fitness_workout_app_1/view/home/workout_trend.dart';
import 'package:fitness_workout_app_1/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:fitness_workout_app_1/view/workout_tracker/workout_schedule_store.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void _addEntry({
  required int id,
  required DateTime date,
  bool done = false,
  String title = 'Workout',
}) {
  WorkoutScheduleStore.add(
    WorkoutScheduleEntry(
      id: id,
      date: date,
      hour: 8,
      minute: 0,
      title: title,
      done: done,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.reset();
    WorkoutScheduleStore.resetForTest();
    DailyTargetStore.resetForTest();
  });

  tearDown(() {
    WorkoutScheduleStore.resetForTest();
    DailyTargetStore.resetForTest();
  });

  group('workout trend', () {
    test('counts the completed workouts of every day of the week', () {
      final now = DateTime(2026, 10, 21, 12);
      _addEntry(id: 1, date: DateTime(2026, 10, 21), done: true);
      _addEntry(id: 2, date: DateTime(2026, 10, 21), done: true);
      _addEntry(id: 3, date: DateTime(2026, 10, 20));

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

    test('falls back to the scheduled entries when nothing is completed', () {
      final now = DateTime(2026, 10, 21, 12);
      _addEntry(id: 1, date: DateTime(2026, 10, 21));
      _addEntry(id: 2, date: DateTime(2026, 10, 21));
      _addEntry(id: 3, date: DateTime(2026, 10, 20));

      final trend = buildWorkoutTrend(
        bucketCount: 7,
        daysPerBucket: 1,
        labelBuilder: (day) => '${day.day}',
        now: now,
      );

      expect(trend.usesCompletion, isFalse);
      expect(trend.values, <int>[0, 0, 0, 0, 0, 1, 2]);
    });

    test('aggregates the monthly range into four weeks', () {
      final now = DateTime(2026, 10, 21, 12);
      _addEntry(id: 1, date: DateTime(2026, 10, 21), done: true);
      _addEntry(id: 2, date: DateTime(2026, 10, 2), done: true);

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

      _addEntry(id: 1, date: DateTime.now(), done: true);
      _addEntry(id: 2, date: DateTime.now(), done: true);

      await tester.pumpWidget(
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

      _addEntry(id: 1, date: DateTime.now(), done: true);

      await tester.pumpWidget(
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

    testWidgets('the add target button stores the daily target', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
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
  });
}
