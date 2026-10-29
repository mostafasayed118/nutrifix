import 'dart:io';

import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:fitness_workout_app_1/view/workout_tracker/workout_schedule_store.dart';
import 'package:fitness_workout_app_1/view/workout_tracker/workout_tracker_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory storageDir;

  setUpAll(() {
    storageDir = Directory.systemTemp.createTempSync('workout_tracker_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => storageDir.path,
    );
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      null,
    );
    try {
      storageDir.deleteSync(recursive: true);
    } catch (_) {
      // The storage file may still be locked on Windows.
    }
  });

  setUp(WorkoutScheduleStore.resetForTest);

  Future<void> pumpTracker(
    WidgetTester tester, {
    WorkoutScheduleEntry? entry,
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.runAsync(() async {
      await GetStorage.init();
      await GetStorage().erase();
      await WorkoutScheduleStore.load();
    });
    if (entry != null) {
      await WorkoutScheduleStore.add(entry);
    }

    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: WorkoutTrackerView(),
      ),
    );
    await tester.pump();
  }

  testWidgets('renders the workout tracker sections', (tester) async {
    await pumpTracker(tester);

    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.workoutTracker), findsOneWidget);
    expect(find.text(AppStrings.dailyWorkout), findsOneWidget);
    expect(find.text(AppStrings.upcomingWorkout), findsOneWidget);
    expect(find.text('Plan Generator'), findsAtLeastNWidgets(1));
  });

  testWidgets('empty store shows the empty state, not demo workouts', (
    tester,
  ) async {
    await pumpTracker(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('No scheduled workouts yet'), findsOneWidget);
    expect(find.text('Add Schedule'), findsOneWidget);
    expect(find.text('Full body Workout'), findsNothing);
    expect(find.text('Today, 03:00pm'), findsNothing);
    expect(find.text('June 05, 02:00pm'), findsNothing);
    expect(find.text(AppStrings.sunday), findsNothing);
  });

  testWidgets('stored entry drives upcoming rows and the chart', (
    tester,
  ) async {
    final entryDate = DateTime.now().add(const Duration(days: 1));
    await pumpTracker(
      tester,
      entry: WorkoutScheduleEntry(
        id: 1,
        date: entryDate,
        hour: 21,
        minute: 15,
        title: 'Evening Yoga',
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Evening Yoga'), findsNWidgets(2));
    expect(find.textContaining('9:15 PM'), findsNWidgets(2));
    expect(find.text('No scheduled workouts yet'), findsNothing);

    final weekdayLabels = [
      AppStrings.monday,
      AppStrings.tuesday,
      AppStrings.wednesday,
      AppStrings.thursday,
      AppStrings.friday,
      AppStrings.saturday,
      AppStrings.sunday,
    ];
    expect(find.text(weekdayLabels[entryDate.weekday - 1]), findsOneWidget);
  });
}
