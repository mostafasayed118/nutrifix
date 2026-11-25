import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/workout_tracker/exercises_step_details.dart';
import 'package:fitness_workout_app_1/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:fitness_workout_app_1/view/workout_tracker/workout_schedule_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';

import '../../support/temp_storage.dart';

Widget _app(Map<String, String> eObj, {int? entryId}) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: ExercisesStepDetails(eObj: eObj, entryId: entryId),
  );
}

void main() {
  setUpAll(() async {
    await initIsolatedGetStorage('exercises_step_details');
  });

  setUp(() async {
    WorkoutScheduleStore.resetForTest();
    await GetStorage().erase();
  });

  tearDown(WorkoutScheduleStore.resetForTest);

  testWidgets('omits the fabricated calorie value', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(const {'title': 'Leg day'}));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Calories'), findsNothing);
  });

  testWidgets('renders the exercise value when provided', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _app(const {'title': 'Leg day', 'value': '05:00'}),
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

    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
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
          eObj: {'title': 'Leg day'},
          entryId: 1,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('HOST'), findsOneWidget);
    final entry = WorkoutScheduleStore.entries.single;
    expect(entry.done, isTrue);
    expect(entry.caloriesKcal, 210);
    expect(entry.durationMinutes, 32);
  });
}
