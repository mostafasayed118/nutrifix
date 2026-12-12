import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/home/finished_workout_view.dart';
import 'package:nutrifix/view/workout_tracker/exercises_step_details.dart';
import 'package:nutrifix/view/workout_tracker/models/exercise_step_details_data.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_store.dart';

import '../../support/pump_app.dart';
import '../../support/temp_storage.dart';

Widget _app(WorkoutStepDetailsData eObj, {int? entryId}) {
  return MaterialApp(
    navigatorKey: AppRoutes.rootNavigatorKey,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: ExercisesStepDetails(eObj: eObj, entryId: entryId),
  );
}

void main() {
  setUpAll(() async {
    await initIsolatedAppStorage('exercises_step_details');
  });

  setUp(() async {
    WorkoutScheduleStore.instance.resetForTest();
    await AppStorage().erase();
  });

  tearDown(WorkoutScheduleStore.instance.resetForTest);

  testWidgets('omits the fabricated calorie value', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(_app(const WorkoutStepDetailsData(title: 'Leg day')));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Calories'), findsNothing);
  });

  testWidgets('renders the exercise value when provided', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      _app(const WorkoutStepDetailsData(title: 'Leg day', value: '05:00')),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('05:00'), findsOneWidget);
  });

  testWidgets('Save marks the entry done without dropping its metrics', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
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

    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpApp(
      MaterialApp(
        navigatorKey: navigatorKey,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: const Scaffold(body: Center(child: Text('HOST'))),
      ),
    );
    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (context) => const ExercisesStepDetails(
          eObj: WorkoutStepDetailsData(title: 'Leg day'),
          entryId: 1,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(FinishedWorkoutView), findsOneWidget);
    expect(find.text('HOST'), findsNothing);
    final entry = WorkoutScheduleStore.instance.entries.single;
    expect(entry.done, isTrue);
    expect(entry.caloriesKcal, 210);
    expect(entry.durationMinutes, 32);
  });

  testWidgets('Save without an entry id marks nothing done', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.runAsync(WorkoutScheduleStore.instance.load);
    await WorkoutScheduleStore.instance.add(
      WorkoutScheduleEntry(
        id: 9,
        date: DateTime.now(),
        hour: 9,
        minute: 0,
        title: 'Today Ride',
      ),
    );

    await tester.pumpApp(_app(const WorkoutStepDetailsData(title: 'Leg day')));
    await tester.pump();
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(
      find.text('Open this from a scheduled workout'),
      findsOneWidget,
    );
    expect(WorkoutScheduleStore.instance.entries.single.done, isFalse);
  });
}
