import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:fitness_workout_app_1/view/workout_tracker/workout_schedule_store.dart';
import 'package:fitness_workout_app_1/view/workout_tracker/workout_schedule_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../support/temp_storage.dart';

void main() {
  setUpAll(() async {
    await initIsolatedGetStorage('workout_schedule_view');
  });

  setUp(() async {
    WorkoutScheduleStore.resetForTest();
    await GetStorage().erase();
  });

  testWidgets('renders the schedule title, empty state and add control', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Get.reset();
    await tester.runAsync(WorkoutScheduleStore.load);

    await tester.pumpWidget(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: WorkoutScheduleView(),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Workout Schedule'), findsOneWidget);
    expect(find.text('No scheduled workouts yet'), findsOneWidget);
    expect(find.text('Add Schedule'), findsOneWidget);
  });

  testWidgets('renders a stored entry and marks it done', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Get.reset();
    await tester.runAsync(WorkoutScheduleStore.load);
    await WorkoutScheduleStore.add(
      WorkoutScheduleEntry(
        id: 1,
        date: DateTime.now(),
        hour: 9,
        minute: 0,
        title: 'Morning Run',
      ),
    );

    await tester.pumpWidget(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: WorkoutScheduleView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Morning Run'), findsOneWidget);

    await tester.tap(find.textContaining('Morning Run'));
    await tester.pumpAndSettle();

    expect(find.text('Mark As Done'), findsOneWidget);
    await tester.tap(find.text('Mark As Done'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(WorkoutScheduleStore.entries.single.done, isTrue);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  testWidgets('shows the saved minute of a scheduled entry', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Get.reset();
    await tester.runAsync(WorkoutScheduleStore.load);
    await WorkoutScheduleStore.add(
      WorkoutScheduleEntry(
        id: 1,
        date: DateTime.now(),
        hour: 9,
        minute: 30,
        title: 'Morning Stretch',
      ),
    );

    await tester.pumpWidget(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: WorkoutScheduleView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.text('Morning Stretch, 9:30 AM'), findsOneWidget);
  });

  testWidgets('marking done keeps the stored kcal and duration',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Get.reset();
    await tester.runAsync(WorkoutScheduleStore.load);
    await WorkoutScheduleStore.add(
      WorkoutScheduleEntry(
        id: 1,
        date: DateTime.now(),
        hour: 9,
        minute: 0,
        title: 'Measured Ride',
        caloriesKcal: 210,
        durationMinutes: 32,
      ),
    );

    await tester.pumpWidget(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: WorkoutScheduleView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.textContaining('Measured Ride'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark As Done'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final entry = WorkoutScheduleStore.entries.single;
    expect(entry.done, isTrue);
    expect(entry.caloriesKcal, 210);
    expect(entry.durationMinutes, 32);

    final stored = GetStorage().read<List>(WorkoutScheduleStore.storageKey)!;
    final row = stored.single as Map;
    expect(row['done'], isTrue);
    expect(row['caloriesKcal'], 210);
    expect(row['durationMinutes'], 32);
  });
}
