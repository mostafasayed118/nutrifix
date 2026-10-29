import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/home/widgets/workout_progress_card.dart';
import 'package:fitness_workout_app_1/view/home/workout_trend.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const weeklyTrend = WorkoutTrend(
  labels: <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ],
  values: <int>[1, 2, 0, 3, 1, 0, 2],
  bucketStarts: <DateTime>[],
  usesCompletion: false,
);

const monthlyTrend = WorkoutTrend(
  labels: <String>['1/10', '8/10', '15/10', '22/10'],
  values: <int>[4, 2, 5, 3],
  bucketStarts: <DateTime>[],
  usesCompletion: false,
);

void main() {
  Future<List<bool>> pumpCard(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final received = <bool>[];
    var monthly = false;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => WorkoutProgressCard(
              monthly: monthly,
              trend: monthly ? monthlyTrend : weeklyTrend,
              onRangeChanged: (value) {
                setState(() => monthly = value);
                received.add(value);
              },
              width: 800,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    return received;
  }

  testWidgets('renders the weekly chart', (tester) async {
    final received = await pumpCard(tester);

    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.workoutProgress), findsOneWidget);
    expect(find.byType(LineChart), findsOneWidget);
    expect(find.text(AppStrings.weekly), findsOneWidget);
    expect(find.text('Monday'), findsOneWidget);
    expect(received, isEmpty);
  });

  testWidgets('selecting Monthly reports the range change', (tester) async {
    final received = await pumpCard(tester);

    await tester.tap(find.text(AppStrings.weekly));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text(AppStrings.monthly).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(received, <bool>[true]);
    // The card shows the range it is handed; the monthly labels come from the
    // trend the parent rebuilt, not from anything the card computed itself.
    expect(find.text(AppStrings.monthly), findsOneWidget);
    expect(find.text('1/10'), findsOneWidget);
    expect(find.text('Monday'), findsNothing);
  });
}
