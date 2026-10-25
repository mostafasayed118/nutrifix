import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/workout_tracker/exercises_step_details.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Map<String, String> eObj) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: ExercisesStepDetails(eObj: eObj),
  );
}

void main() {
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
}
