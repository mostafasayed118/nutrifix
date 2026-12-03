import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/core/controller/medicine_controller.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/home/finished_workout_view.dart';
import 'package:nutrifix/view/home/home_view.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_store.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/temp_storage.dart';
import '../../support/pump_app.dart';

WorkoutScheduleEntry _entry(
  int id, {
  required DateTime date,
  String title = 'Evening Yoga',
  bool done = false,
  int? caloriesKcal,
  int? durationMinutes,
}) {
  return WorkoutScheduleEntry(
    id: id,
    date: date,
    hour: 18,
    minute: 0,
    title: title,
    done: done,
    caloriesKcal: caloriesKcal,
    durationMinutes: durationMinutes,
  );
}

Future<void> _seed(WidgetTester tester, List<WorkoutScheduleEntry> entries) {
  return tester.runAsync(() async {
    await WorkoutScheduleStore.load();
    for (final entry in entries) {
      await WorkoutScheduleStore.add(entry);
    }
  });
}

Future<void> _pumpHome(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpApp(
    GetMaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const [Locale('en'), Locale('ar')],
      getPages: AppRoutes.pages,
      routes: AppRoutes.legacyRoutes,
      home: const HomeView(),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedGetStorage('home_latest_workout_metrics');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    Get.reset();
    registerAppDependencies();
    Get.put(MedicineController());
    WorkoutScheduleStore.resetForTest();
    await GetStorage().erase();
  });

  tearDown(WorkoutScheduleStore.resetForTest);

  testWidgets('renders honest placeholders when the entry has no metrics', (
    tester,
  ) async {
    final today = DateTime.now();
    await _seed(tester, [
      _entry(1, date: DateTime(today.year, today.month, today.day)),
    ]);
    await _pumpHome(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('-- | -- minutes'), findsOneWidget);

    await tester.ensureVisible(find.text('Evening Yoga'));
    await tester.tap(find.text('Evening Yoga'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(FinishedWorkoutView), findsOneWidget);
    expect(find.text('-- | -- minutes'), findsOneWidget);
    expect(find.textContaining('kCal'), findsNothing);
    expect(find.text(AppStrings.backToHome), findsOneWidget);
  });

  testWidgets(
      'renders the stored kcal and duration on the row and the '
      'finished screen', (tester) async {
    final today = DateTime.now();
    await _seed(tester, [
      _entry(
        1,
        date: DateTime(today.year, today.month, today.day),
        done: true,
        caloriesKcal: 210,
        durationMinutes: 32,
      ),
    ]);
    await _pumpHome(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('210 kCal | 32 minutes'), findsOneWidget);

    await tester.ensureVisible(find.text('Evening Yoga'));
    await tester.tap(find.text('Evening Yoga'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(FinishedWorkoutView), findsOneWidget);
    expect(find.text('210 kCal | 32 minutes'), findsOneWidget);
  });

  testWidgets('Finished Workout renders the literal kCal unit', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: FinishedWorkoutView(
          entry: _entry(
            1,
            date: DateTime(2026, 11, 25),
            done: true,
            caloriesKcal: 210,
            durationMinutes: 32,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('210 kCal | 32 minutes'), findsOneWidget);
  });

  testWidgets('Finished Workout renders a bare placeholder for null calories', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home:
            FinishedWorkoutView(entry: _entry(2, date: DateTime(2026, 11, 25))),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('-- | -- minutes'), findsOneWidget);
    expect(find.textContaining('kCal'), findsNothing);
  });

  testWidgets('the progress chart series come from the stored schedule', (
    tester,
  ) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final twoDaysAgo = DateTime(now.year, now.month, now.day - 2);
    await _seed(tester, [
      _entry(1, date: today, done: true),
      _entry(2, date: today),
      _entry(3, date: twoDaysAgo, done: true),
    ]);
    await _pumpHome(tester);

    expect(tester.takeException(), isNull);
    final chart = tester.widget<LineChart>(find.byType(LineChart));
    final spots = chart.data.lineBarsData.single.spots;
    expect(spots, hasLength(7));
    // The window ends today, so the last spot is today's completed count and
    // the one five days earlier is the other completed workout. The same-day
    // scheduled entry is not counted because completion tracking is in use.
    expect(spots.last.y, 1);
    expect(spots[4].y, 1);
    expect(spots[5].y, 0);
  });

  testWidgets('the monthly progress chart series come from the stored schedule',
      (
    tester,
  ) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    await _seed(tester, [
      _entry(1, date: today, done: true),
      _entry(2, date: DateTime(now.year, now.month, now.day - 7), done: true),
      _entry(3, date: DateTime(now.year, now.month, now.day - 14), done: true),
      _entry(4, date: DateTime(now.year, now.month, now.day - 21), done: true),
    ]);
    await _pumpHome(tester);

    await tester.ensureVisible(find.text('Weekly'));
    await tester.pump();
    await tester.tap(find.text('Weekly'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Monthly').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    final chart = tester.widget<LineChart>(find.byType(LineChart));
    final spots = chart.data.lineBarsData.single.spots;
    // Four weekly buckets, one completed workout per bucket from the store.
    expect(spots, hasLength(4));
    expect(spots.map((spot) => spot.y).toList(), <double>[1, 1, 1, 1]);
  });
}
