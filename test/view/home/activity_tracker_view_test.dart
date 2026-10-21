import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/home/activity_tracker_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the activity chart and latest activity rows', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: ActivityTrackerView(),
      ),
    );
    await tester.pump();
    // The view loads the persisted workout schedule on startup.
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.activityTracker), findsOneWidget);
    expect(find.text(AppStrings.todayTarget), findsOneWidget);
    expect(find.text(AppStrings.activityProgress), findsOneWidget);
    expect(find.text(AppStrings.latestWorkout), findsOneWidget);
  });
}
