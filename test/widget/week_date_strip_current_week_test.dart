import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/week_date_strip.dart';

import '../support/pump_app.dart';

/// Fixed reference week used by the pinned cases: 22-28 November 2026, which
/// is Sunday to Saturday. Tests never read the wall clock.
DateTime _day(int year, int month, int day) => DateTime(year, month, day);

List<DateTime> _weekOf(DateTime sunday) => <DateTime>[
      for (var offset = 0; offset < DateTime.daysPerWeek; offset++)
        DateTime(sunday.year, sunday.month, sunday.day + offset),
    ];

ValueKey<String> _cellKey(DateTime date) =>
    ValueKey<String>('week-day-${date.year}-${date.month}-${date.day}');

Widget _host(DateTime today) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: Scaffold(
      body: WeekDateStrip(
        today: today,
        selectedDate: today,
        onDateSelected: (_) {},
        weekStartsOn: DateTime.sunday,
      ),
    ),
  );
}

Future<void> _pump(WidgetTester tester, DateTime today) async {
  tester.view.physicalSize = const Size(900, 400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpApp(_host(today));
  await tester.pump();
}

/// The rendered day cells, in strip order.
List<String> _renderedKeys(WidgetTester tester) {
  return tester
      .widgetList<Semantics>(find.byType(Semantics))
      .map((widget) => widget.key)
      .whereType<ValueKey<String>>()
      .map((key) => key.value)
      .where((value) => value.startsWith('week-day-'))
      .toList();
}

void _expectWeek(WidgetTester tester, DateTime sunday) {
  final expected = _weekOf(sunday);
  expect(expected, hasLength(7), reason: 'a week is seven days');
  expect(expected.first.weekday, DateTime.sunday);
  expect(expected.last.weekday, DateTime.saturday);

  final keys = _renderedKeys(tester);
  expect(
    keys,
    expected.map((date) => _cellKey(date).value).toList(),
    reason: 'Sunday-to-Saturday cells in civil-day order',
  );

  final dayBefore = DateTime(sunday.year, sunday.month, sunday.day - 1);
  final dayAfter =
      DateTime(sunday.year, sunday.month, sunday.day + DateTime.daysPerWeek);
  expect(find.byKey(_cellKey(dayBefore)), findsNothing);
  expect(find.byKey(_cellKey(dayAfter)), findsNothing);
}

void main() {
  testWidgets('a Sunday starts the week on that same Sunday', (tester) async {
    final today = _day(2026, 11, 22);
    expect(today.weekday, DateTime.sunday);

    await _pump(tester, today);

    expect(tester.takeException(), isNull);
    _expectWeek(tester, today);
    expect(
      tester.widget<Semantics>(find.byKey(_cellKey(today))).properties.selected,
      isTrue,
    );
  });

  testWidgets('a Wednesday starts the week on the preceding Sunday',
      (tester) async {
    final today = _day(2026, 11, 25);
    expect(today.weekday, DateTime.wednesday);

    await _pump(tester, today);

    expect(tester.takeException(), isNull);
    _expectWeek(tester, _day(2026, 11, 22));
  });

  testWidgets('a Saturday ends the week that started on the preceding Sunday',
      (tester) async {
    final today = _day(2026, 11, 28);
    expect(today.weekday, DateTime.saturday);

    await _pump(tester, today);

    expect(tester.takeException(), isNull);
    final sunday = _day(2026, 11, 22);
    _expectWeek(tester, sunday);
    expect(
      _renderedKeys(tester).last,
      _cellKey(today).value,
      reason: 'the injected Saturday is the last day of its own week',
    );
  });

  testWidgets('computes the week across a month and year boundary',
      (tester) async {
    final today = _day(2027, 1, 1);
    expect(today.weekday, DateTime.friday);

    await _pump(tester, today);

    expect(tester.takeException(), isNull);
    _expectWeek(tester, _day(2026, 12, 27));
  });
}
