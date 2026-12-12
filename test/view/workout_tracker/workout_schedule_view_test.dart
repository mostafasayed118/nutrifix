import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_repository.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_store.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_view.dart';

import '../../support/pump_app.dart';
import '../../support/temp_storage.dart';

void main() {
  setUpAll(() async {
    await initIsolatedAppStorage('workout_schedule_view');
  });

  setUp(() async {
    WorkoutScheduleStore.instance.resetForTest();
    await AppStorage().erase();
  });

  testWidgets('renders the schedule title, empty state and add control', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(WorkoutScheduleStore.instance.load);

    await tester.pumpApp(
      const MaterialApp(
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
    await tester.runAsync(WorkoutScheduleStore.instance.load);
    await WorkoutScheduleStore.instance.add(
      WorkoutScheduleEntry(
        id: 1,
        date: DateTime.now(),
        hour: 9,
        minute: 0,
        title: 'Morning Run',
      ),
    );

    await tester.pumpApp(
      const MaterialApp(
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
    expect(WorkoutScheduleStore.instance.entries.single.done, isTrue);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  testWidgets('shows the saved minute of a scheduled entry', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(WorkoutScheduleStore.instance.load);
    await WorkoutScheduleStore.instance.add(
      WorkoutScheduleEntry(
        id: 1,
        date: DateTime.now(),
        hour: 9,
        minute: 30,
        title: 'Morning Stretch',
      ),
    );

    await tester.pumpApp(
      const MaterialApp(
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
    await tester.runAsync(WorkoutScheduleStore.instance.load);
    await WorkoutScheduleStore.instance.add(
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

    await tester.pumpApp(
      const MaterialApp(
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
    final entry = WorkoutScheduleStore.instance.entries.single;
    expect(entry.done, isTrue);
    expect(entry.caloriesKcal, 210);
    expect(entry.durationMinutes, 32);

    final stored =
        AppStorage().read<List>(WorkoutScheduleRepository.defaultStorageKey)!;
    final row = stored.single as Map;
    expect(row['done'], isTrue);
    expect(row['caloriesKcal'], 210);
    expect(row['durationMinutes'], 32);
  });
}
