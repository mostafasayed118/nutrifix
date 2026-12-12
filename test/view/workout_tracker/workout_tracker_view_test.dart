import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_store.dart';
import 'package:nutrifix/view/workout_tracker/workout_tracker_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  setUp(WorkoutScheduleStore.instance.resetForTest);

  Future<void> pumpTracker(
    WidgetTester tester, {
    WorkoutScheduleEntry? entry,
    List<WorkoutScheduleEntry> extraEntries = const [],
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.runAsync(() async {
      await AppStorage.init();
      await AppStorage().erase();
      await WorkoutScheduleStore.instance.load();
    });
    if (entry != null) {
      await WorkoutScheduleStore.instance.add(entry);
    }
    for (final extra in extraEntries) {
      await WorkoutScheduleStore.instance.add(extra);
    }

    await tester.pumpApp(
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
    expect(find.text(AppLocalizationsEn().workoutTracker), findsOneWidget);
    expect(find.text(AppLocalizationsEn().dailyWorkout), findsOneWidget);
    expect(find.text(AppLocalizationsEn().upcomingWorkout), findsOneWidget);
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
    expect(find.text(AppLocalizationsEn().sunday), findsNothing);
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
      AppLocalizationsEn().monday,
      AppLocalizationsEn().tuesday,
      AppLocalizationsEn().wednesday,
      AppLocalizationsEn().thursday,
      AppLocalizationsEn().friday,
      AppLocalizationsEn().saturday,
      AppLocalizationsEn().sunday,
    ];
    expect(find.text(weekdayLabels[entryDate.weekday - 1]), findsOneWidget);
  });

  testWidgets('both chart lines count the stored entries per weekday', (
    tester,
  ) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    await pumpTracker(
      tester,
      extraEntries: [
        WorkoutScheduleEntry(
          id: 1,
          date: yesterday,
          hour: 8,
          minute: 0,
          title: 'Yesterday Run',
          done: true,
          caloriesKcal: 210,
          durationMinutes: 32,
        ),
        WorkoutScheduleEntry(
          id: 2,
          date: today,
          hour: 9,
          minute: 0,
          title: 'Today Ride',
          done: true,
        ),
        WorkoutScheduleEntry(
          id: 3,
          date: today,
          hour: 18,
          minute: 0,
          title: 'Today Yoga',
        ),
      ],
    );

    expect(tester.takeException(), isNull);
    final chart = tester.widget<LineChart>(find.byType(LineChart));
    expect(chart.data.lineBarsData, hasLength(2));

    final all = chart.data.lineBarsData[0].spots;
    final done = chart.data.lineBarsData[1].spots;
    final todayIndex = today.weekday % 7;
    final yesterdayIndex = yesterday.weekday % 7;

    expect(all[todayIndex].y, 2);
    expect(done[todayIndex].y, 1);
    expect(all[yesterdayIndex].y, 1);
    expect(done[yesterdayIndex].y, 1);
  });

  testWidgets('the detail metrics show the stored duration and calories', (
    tester,
  ) async {
    final now = DateTime.now();
    await pumpTracker(
      tester,
      entry: WorkoutScheduleEntry(
        id: 1,
        date: DateTime(now.year, now.month, now.day),
        hour: 9,
        minute: 0,
        title: 'Measured Ride',
        done: true,
        caloriesKcal: 210,
        durationMinutes: 32,
      ),
    );

    await tester.tap(find.text('Measured Ride'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      find.text('Today | 9:00 AM | 32 minutes | 210 Calories Burn'),
      findsOneWidget,
    );
  });
}
