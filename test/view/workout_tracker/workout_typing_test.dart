import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/workout_tracker/exercises_step_details.dart';
import 'package:nutrifix/view/workout_tracker/models/exercise_step_details_data.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_detail_data.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/workout_detail_view.dart';
import 'package:nutrifix/widget/step_detail_row.dart';
import 'package:nutrifix/widget/upcoming_workout_row.dart';
import 'package:nutrifix/widget/what_train_row.dart';

import '../../support/pump_app.dart';

Widget _host(Widget home) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: home,
  );
}

const _img = 'assets/images/logo_1.png';

void main() {
  group('WorkoutDetailView typing', () {
    testWidgets('renders a complete typed model', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpApp(
        _host(
          const WorkoutDetailView(
            dObj: WorkoutDetailData(
              title: 'Full body Workout',
              exercisesLabel: '11 Exercises',
              time: '32 mins',
              difficulty: 'Beginner',
              equipment: ['Mat'],
              exercises: [
                WorkoutExerciseEntry(name: 'Goblet Squat', detail: '15x'),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Full body Workout'), findsOneWidget);
      expect(find.text('Beginner'), findsOneWidget);
      expect(find.text('Mat'), findsOneWidget);
      expect(find.text('Goblet Squat'), findsOneWidget);
    });

    testWidgets('renders an empty model without null text', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpApp(
        _host(const WorkoutDetailView(dObj: WorkoutDetailData())),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.textContaining('null'), findsNothing);
      expect(find.text('Start Workout'), findsOneWidget);
    });

    testWidgets('renders numeric duration and calories as numbers', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpApp(
        _host(
          const WorkoutDetailView(
            dObj: WorkoutDetailData(
              title: 'Evening Yoga',
              durationMinutes: 32,
              calories: 210,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('32 minutes | 210 Calories Burn'), findsOneWidget);
    });
  });

  group('ExercisesStepDetails typing', () {
    testWidgets('renders a complete typed model with steps', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpApp(
        _host(
          const ExercisesStepDetails(
            eObj: WorkoutStepDetailsData(
              title: 'Leg day',
              value: '05:00',
              steps: [
                ExerciseStep(
                    number: '01', title: 'Spread arms', detail: 'Wide'),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Leg day'), findsOneWidget);
      expect(find.text('05:00'), findsOneWidget);
      expect(find.text('Spread arms'), findsOneWidget);
      expect(find.text('Wide'), findsOneWidget);
    });

    testWidgets('renders an empty model without null text', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpApp(
        _host(const ExercisesStepDetails(eObj: WorkoutStepDetailsData())),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.textContaining('null'), findsNothing);
    });
  });

  group('WhatTrainRow typing', () {
    testWidgets('renders a complete typed model', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpApp(
        _host(
          const Scaffold(
            body: WhatTrainRow(
              wObj: WorkoutDetailData(
                image: _img,
                title: 'Full body',
                exercisesLabel: '11 Exercises',
                time: '32 mins',
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Full body'), findsOneWidget);
      expect(find.text('11 Exercises | 32 mins '), findsOneWidget);
    });

    testWidgets('renders an empty model without null text', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpApp(
        _host(
          const Scaffold(body: WhatTrainRow(wObj: WorkoutDetailData())),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.textContaining('null'), findsNothing);
    });
  });

  group('UpcomingWorkoutRow typing', () {
    testWidgets('renders a complete typed model', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpApp(
        _host(
          const Scaffold(
            body: UpcomingWorkoutRow(
              wObj: UpcomingWorkoutData(
                image: _img,
                title: 'Morning run',
                time: 'Today, 9:15 PM',
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Morning run'), findsOneWidget);
      expect(find.text('Today, 9:15 PM'), findsOneWidget);
    });

    testWidgets('renders an empty model without null text', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpApp(
        _host(
          const Scaffold(body: UpcomingWorkoutRow(wObj: UpcomingWorkoutData())),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.textContaining('null'), findsNothing);
    });
  });
}
