import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/workout_tracker/workout_tracker_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the workout tracker sections', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: WorkoutTrackerView(),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.workoutTracker), findsOneWidget);
    expect(find.text(AppStrings.dailyWorkout), findsOneWidget);
    expect(find.text(AppStrings.upcomingWorkout), findsOneWidget);
    expect(find.text(AppStrings.workoutFullbody), findsNWidgets(2));
    expect(find.text('Plan Generator'), findsAtLeastNWidgets(1));
  });
}
