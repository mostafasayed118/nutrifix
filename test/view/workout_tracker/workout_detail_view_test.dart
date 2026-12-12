import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/workout_tracker/exercises_step_details.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_detail_data.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/workout_detail_view.dart';

import '../../support/pump_app.dart';

Widget _app(WorkoutDetailData dObj) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: WorkoutDetailView(dObj: dObj),
  );
}

void main() {
  testWidgets('renders the workout details and start control', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      _app(const WorkoutDetailData(
        image: 'assets/images/Workout1.png',
        title: 'Full body Workout',
        exercisesLabel: '11 Exercises',
        time: '32 mins',
      )),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Full body Workout'), findsOneWidget);
    // No difficulty/exercises/equipment in the entry: nothing fabricated.
    expect(find.text('Beginner'), findsNothing);
    expect(find.text("You'll Need"), findsNothing);
    expect(find.text('Jumping Jack'), findsNothing);
    expect(find.text('Start Workout'), findsOneWidget);
  });

  testWidgets('omits calories and schedule when the model has none', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(_app(const WorkoutDetailData(title: 'Evening Yoga')));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Calories'), findsNothing);
    expect(find.text('Schedule Workout'), findsNothing);
    expect(find.textContaining('2/17'), findsNothing);
  });

  testWidgets('renders real calories and schedule when provided', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      _app(const WorkoutDetailData(
        title: 'Evening Yoga',
        exercisesLabel: '11 Exercises',
        time: '32 mins',
        calories: 210,
        schedule: 'Tomorrow, 9:15 PM',
      )),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(
      find.text('11 Exercises | 32 mins | 210 Calories Burn'),
      findsOneWidget,
    );
    expect(find.text('Schedule Workout'), findsOneWidget);
    expect(find.text('Tomorrow, 9:15 PM'), findsOneWidget);
  });

  testWidgets('renders the entry exercises, equipment and difficulty', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      _app(const WorkoutDetailData(
        title: 'Morning Circuit',
        difficulty: 'Advanced',
        equipment: ['Kettlebell', 'Mat'],
        exercises: [
          WorkoutExerciseEntry(name: 'Goblet Squat', detail: '15x'),
          WorkoutExerciseEntry(name: 'Deadlift', detail: '10x'),
        ],
      )),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Advanced'), findsOneWidget);
    expect(find.text("You'll Need"), findsOneWidget);
    expect(find.text('Kettlebell'), findsOneWidget);
    expect(find.text('Mat'), findsOneWidget);
    expect(find.text('Goblet Squat'), findsOneWidget);
    expect(find.text('Deadlift'), findsOneWidget);
    expect(find.text('Jumping Jack'), findsNothing);
  });

  testWidgets('Start Workout carries the schedule entry id', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      _app(const WorkoutDetailData(title: 'Evening Yoga', id: 7)),
    );
    await tester.pump();

    await tester.ensureVisible(find.text('Start Workout'));
    await tester.tap(find.text('Start Workout'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final details = tester.widget<ExercisesStepDetails>(
      find.byType(ExercisesStepDetails),
    );
    expect(details.entryId, 7);
  });
}
