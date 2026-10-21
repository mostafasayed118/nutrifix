import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/workout_tracker/workout_detail_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the workout details and start control', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: WorkoutDetailView(
          dObj: {
            'image': 'assets/images/Workout1.png',
            'title': 'Full body Workout',
            'exercises': '11 Exercises',
            'time': '32 mins',
          },
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Full body Workout'), findsOneWidget);
    expect(find.text('Beginner'), findsOneWidget);
    expect(find.text("You'll Need"), findsOneWidget);
    expect(find.text('Start Workout'), findsOneWidget);
  });
}
