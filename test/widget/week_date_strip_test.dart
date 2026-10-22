import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/widget/week_date_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

Widget _host(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: Scaffold(body: child),
  );
}

void main() {
  final today = DateUtils.dateOnly(DateTime.now());
  final tomorrow = today.add(const Duration(days: 1));

  testWidgets('renders the window with the weekday label of the selection',
      (tester) async {
    await tester.pumpWidget(
      _host(
        WeekDateStrip(
          selectedDate: today,
          onDateSelected: (_) {},
          pastDays: 2,
          futureDays: 2,
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text(DateFormat.E('en').format(today)), findsOneWidget);
    expect(find.text('${today.day}'), findsOneWidget);
    expect(find.text('${tomorrow.day}'), findsOneWidget);
  });

  testWidgets('reports the tapped day', (tester) async {
    DateTime? tapped;
    await tester.pumpWidget(
      _host(
        WeekDateStrip(
          selectedDate: today,
          onDateSelected: (date) => tapped = date,
          pastDays: 2,
          futureDays: 2,
        ),
      ),
    );
    await tester.pump();

    // Index 0 is today-2, so index 3 is tomorrow.
    await tester.tap(find.byType(InkWell).at(3));
    await tester.pump();

    expect(tapped, isNotNull);
    expect(DateUtils.isSameDay(tapped, tomorrow), isTrue);
  });

  testWidgets('marks every day as a button labelled with the full date',
      (tester) async {
    await tester.pumpWidget(
      _host(
        WeekDateStrip(
          selectedDate: today,
          onDateSelected: (_) {},
          pastDays: 2,
          futureDays: 2,
        ),
      ),
    );
    await tester.pump();

    Semantics cellFor(DateTime date) => tester.widget<Semantics>(
          find.byKey(
            ValueKey<String>(
              'week-day-${date.year}-${date.month}-${date.day}',
            ),
          ),
        );

    final tomorrowCell = cellFor(tomorrow);
    expect(tomorrowCell.properties.button, isTrue);
    expect(tomorrowCell.properties.selected, isFalse);
    expect(
      tomorrowCell.properties.label,
      DateFormat.yMMMMd('en').format(tomorrow),
    );

    final todayCell = cellFor(today);
    expect(todayCell.properties.selected, isTrue);
  });

  testWidgets('renders under the Arabic locale with localized labels',
      (tester) async {
    await tester.pumpWidget(
      _host(
        WeekDateStrip(
          selectedDate: today,
          onDateSelected: (_) {},
          pastDays: 2,
          futureDays: 2,
        ),
        locale: const Locale('ar'),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text(DateFormat.E('ar').format(today)), findsOneWidget);
  });

  testWidgets('accepts a selection that changes from the parent',
      (tester) async {
    Future<void> pumpWith(DateTime selected) async {
      await tester.pumpWidget(
        _host(
          WeekDateStrip(
            selectedDate: selected,
            onDateSelected: (_) {},
            pastDays: 2,
            futureDays: 2,
          ),
        ),
      );
      await tester.pump();
    }

    await pumpWith(today);
    await pumpWith(today.subtract(const Duration(days: 2)));
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
  });
}
