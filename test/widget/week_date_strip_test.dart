import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/widget/week_date_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

/// Fixed reference day. Tests must never read the wall clock, and
/// 2026-10-29 is the civil day Egypt switches daylight saving off, so a
/// 24-hour `Duration` step from its midnight lands back on the same date.
final DateTime _today = DateTime(2026, 10, 29);

const int _pastDays = 2;
const int _futureDays = 2;

/// The window the strip has to render, built one civil day at a time.
List<DateTime> get _window => <DateTime>[
      for (var offset = -_pastDays; offset <= _futureDays; offset++)
        DateTime(_today.year, _today.month, _today.day + offset),
    ];

Widget _host(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: Scaffold(body: child),
  );
}

Widget _strip({
  DateTime? selected,
  ValueChanged<DateTime>? onDateSelected,
  Locale locale = const Locale('en'),
}) {
  return _host(
    WeekDateStrip(
      today: _today,
      selectedDate: selected ?? _today,
      onDateSelected: onDateSelected ?? (_) {},
      pastDays: _pastDays,
      futureDays: _futureDays,
    ),
    locale: locale,
  );
}

ValueKey<String> _cellKey(DateTime date) =>
    ValueKey<String>('week-day-${date.year}-${date.month}-${date.day}');

void main() {
  testWidgets('renders one cell per consecutive civil day with its weekday',
      (tester) async {
    await tester.pumpWidget(_strip());
    await tester.pump();

    expect(tester.takeException(), isNull);
    final window = _window;
    expect(window, hasLength(5));

    for (final date in window) {
      expect(
        find.text(DateFormat.E('en').format(date)),
        findsOneWidget,
        reason: 'weekday label of $date',
      );
      expect(
        find.text('${date.day}'),
        findsOneWidget,
        reason: 'day number of $date',
      );
    }
  });

  testWidgets('marks every day as a button labelled with the full date',
      (tester) async {
    await tester.pumpWidget(_strip());
    await tester.pump();

    final cells = tester
        .widgetList<Semantics>(find.byType(Semantics))
        .where((widget) {
      final key = widget.key;
      return key is ValueKey<String> && key.value.startsWith('week-day-');
    }).toList();

    expect(cells, hasLength(_window.length));
    expect(
      cells.map((widget) => widget.key).toSet(),
      hasLength(_window.length),
      reason: 'every rendered day needs its own semantics key',
    );

    Semantics cellFor(DateTime date) => tester.widget<Semantics>(
          find.byKey(_cellKey(date)),
        );

    for (final date in _window) {
      final cell = cellFor(date);
      expect(cell.properties.button, isTrue, reason: 'button of $date');
      expect(
        cell.properties.label,
        DateFormat.yMMMMd('en').format(date),
        reason: 'full date label of $date',
      );
      expect(
        cell.properties.selected,
        date == _today,
        reason: 'selection of $date',
      );
    }
  });

  testWidgets('reports exactly the tapped civil day', (tester) async {
    DateTime? tapped;
    await tester.pumpWidget(_strip(onDateSelected: (date) => tapped = date));
    await tester.pump();

    // Index 0 is today-2, so index 3 is tomorrow: the day after the
    // daylight-saving switch, not 23:00 of the reference day.
    await tester.tap(find.byType(InkWell).at(3));
    await tester.pump();

    expect(tapped, DateTime(2026, 10, 30));
    expect(tapped?.hour, 0);
    expect(tapped?.minute, 0);
  });

  testWidgets('renders under the Arabic locale with localized labels',
      (tester) async {
    await tester.pumpWidget(_strip(locale: const Locale('ar')));
    await tester.pump();

    expect(tester.takeException(), isNull);
    for (final date in _window) {
      expect(
        find.text(DateFormat.E('ar').format(date)),
        findsOneWidget,
        reason: 'Arabic weekday label of $date',
      );
    }
  });

  testWidgets('moves the selected cell when the parent changes the selection',
      (tester) async {
    await tester.pumpWidget(_strip());
    await tester.pump();

    Semantics cellFor(DateTime date) => tester.widget<Semantics>(
          find.byKey(_cellKey(date)),
        );

    expect(cellFor(_today).properties.selected, isTrue);

    final nextDay = DateTime(_today.year, _today.month, _today.day + 1);
    await tester.pumpWidget(_strip(selected: nextDay));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(cellFor(nextDay).properties.selected, isTrue);
    expect(cellFor(_today).properties.selected, isFalse);
  });
}
