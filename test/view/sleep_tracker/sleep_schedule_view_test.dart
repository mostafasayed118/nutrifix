import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/sleep_tracker/models/sleep_alarm.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_alarm_store.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_schedule_view.dart';

import '../../support/pump_app.dart';
import '../../support/temp_storage.dart';

void main() {
  setUpAll(() async {
    await initIsolatedAppStorage('sleep_schedule_view');
  });

  setUp(() async {
    SleepAlarmStore.instance.resetForTest();
    await AppStorage().erase();
  });

  testWidgets('renders the sleep schedule title, empty state and add control', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(SleepAlarmStore.instance.load);

    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: SleepScheduleView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.text('Sleep Schedule'), findsOneWidget);
    expect(find.text('No sleep alarms yet'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });

  testWidgets('renders a stored alarm card', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(SleepAlarmStore.instance.load);
    await SleepAlarmStore.instance.add(
      SleepAlarm(
        id: 1,
        bedHour: 21,
        bedMinute: 30,
        wakeHour: 5,
        wakeMinute: 10,
      ),
    );

    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: SleepScheduleView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.text('Bedtime 09:30 PM'), findsOneWidget);
    expect(find.text('Wake up 05:10 AM | Every day'), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline), findsOneWidget);
  });

  testWidgets('computes tonight duration and percentage from the alarm', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(SleepAlarmStore.instance.load);
    await SleepAlarmStore.instance.add(
      SleepAlarm(
        id: 1,
        bedHour: 22,
        bedMinute: 0,
        wakeHour: 6,
        wakeMinute: 10,
      ),
    );

    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: SleepScheduleView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(
      find.text('You will get 8 hours | 10 minutes\nfor tonight'),
      findsOneWidget,
    );
    expect(find.text('96%'), findsOneWidget);
  });

  testWidgets('clamps the tonight percentage at 100', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(SleepAlarmStore.instance.load);
    await SleepAlarmStore.instance.add(
      SleepAlarm(
        id: 1,
        bedHour: 21,
        bedMinute: 0,
        wakeHour: 8,
        wakeMinute: 0,
      ),
    );

    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: SleepScheduleView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(
      find.text('You will get 11 hours | 0 minutes\nfor tonight'),
      findsOneWidget,
    );
    expect(find.text('100%'), findsOneWidget);
  });

  testWidgets('hides the tonight card when every alarm is disabled', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(SleepAlarmStore.instance.load);
    await SleepAlarmStore.instance.add(
      SleepAlarm(
        id: 1,
        bedHour: 22,
        bedMinute: 0,
        wakeHour: 6,
        wakeMinute: 10,
        enabled: false,
      ),
    );

    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: SleepScheduleView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.textContaining('for tonight'), findsNothing);
    expect(find.text('96%'), findsNothing);
  });

  testWidgets('the list follows the selected week day', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    await tester.runAsync(SleepAlarmStore.instance.load);
    await SleepAlarmStore.instance.add(
      SleepAlarm(
        id: 1,
        bedHour: 21,
        bedMinute: 30,
        wakeHour: 5,
        wakeMinute: 10,
        days: [now.weekday],
      ),
    );
    await SleepAlarmStore.instance.add(
      SleepAlarm(
        id: 2,
        bedHour: 23,
        bedMinute: 15,
        wakeHour: 7,
        wakeMinute: 45,
        days: [tomorrow.weekday],
      ),
    );

    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: SleepScheduleView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.textContaining('09:30 PM'), findsOneWidget);
    expect(find.textContaining('11:15 PM'), findsNothing);

    final cellKey = ValueKey<String>(
      'week-day-${tomorrow.year}-${tomorrow.month}-${tomorrow.day}',
    );
    await tester.ensureVisible(find.byKey(cellKey));
    await tester.tap(find.byKey(cellKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.textContaining('11:15 PM'), findsOneWidget);
    expect(find.textContaining('09:30 PM'), findsNothing);
  });
}
