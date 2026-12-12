import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';
import 'package:nutrifix/view/home/widgets/workout_progress_card.dart';
import 'package:nutrifix/view/home/workout_trend.dart';

import '../../../support/pump_app.dart';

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
    await tester.pumpApp(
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
    expect(find.text(AppLocalizationsEn().workoutProgress), findsOneWidget);
    expect(find.byType(LineChart), findsOneWidget);
    expect(find.text(AppLocalizationsEn().weekly), findsOneWidget);
    expect(find.text('Monday'), findsOneWidget);
    expect(received, isEmpty);
  });

  testWidgets('selecting Monthly reports the range change', (tester) async {
    final received = await pumpCard(tester);

    await tester.tap(find.text(AppLocalizationsEn().weekly));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text(AppLocalizationsEn().monthly).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(received, <bool>[true]);
    // The card shows the range it is handed; the monthly labels come from the
    // trend the parent rebuilt, not from anything the card computed itself.
    expect(find.text(AppLocalizationsEn().monthly), findsOneWidget);
    expect(find.text('1/10'), findsOneWidget);
    expect(find.text('Monday'), findsNothing);
  });

  testWidgets('right axis labels workout counts, not percentages',
      (tester) async {
    await pumpCard(tester);

    final labels = chartTexts(tester);

    expect(labels.where((text) => text.contains('%')), isEmpty);
    // Weekly max is 3, so the count axis has to reach it with whole ticks.
    expect(labels, containsAll(<String>['0', '1', '2', '3']));
  });

  testWidgets('right axis keeps readable ticks when the maximum is 1',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: Scaffold(
          body: WorkoutProgressCard(
            monthly: false,
            trend: WorkoutTrend(
              labels: <String>['Monday', 'Tuesday'],
              values: <int>[1, 0],
              bucketStarts: <DateTime>[],
              usesCompletion: false,
            ),
            onRangeChanged: _ignoreRange,
            width: 800,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final labels = chartTexts(tester);

    expect(labels, contains('0'));
    expect(labels, contains('1'));
  });

  testWidgets('tooltip names the bucket and its count', (tester) async {
    await pumpCard(tester);

    var data = tester.widget<LineChart>(find.byType(LineChart)).data;
    final bar = data.lineBarsData.single;
    // Drive the chart the same way a tap does: the touch callback turns the
    // tapped spot into the tooltip the painter then draws.
    data.lineTouchData.touchCallback!(
      FlTapUpEvent(TapUpDetails(kind: PointerDeviceKind.touch)),
      LineTouchResponse(<TouchLineBarSpot>[
        TouchLineBarSpot(bar, 0, bar.spots.first, 0),
      ]),
    );
    await tester.pump();

    data = tester.widget<LineChart>(find.byType(LineChart)).data;
    expect(data.showingTooltipIndicators, hasLength(1));
    final items = data.lineTouchData.touchTooltipData.getTooltipItems(
      data.showingTooltipIndicators.single.showingSpots,
    );

    expect(items.single?.text, 'Monday: 1');
  });
}

void _ignoreRange(bool _) {}

/// Every text the chart itself draws, axis titles included.
List<String> chartTexts(WidgetTester tester) {
  return tester
      .widgetList<Text>(
        find.descendant(
          of: find.byType(LineChart),
          matching: find.byType(Text),
        ),
      )
      .map((text) => text.data ?? '')
      .toList();
}
