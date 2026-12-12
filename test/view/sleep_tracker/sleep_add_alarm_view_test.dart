import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/sleep_tracker/models/sleep_alarm.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_add_alarm_view.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_alarm_scheduler.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_alarm_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    SleepAlarmStore.instance.resetForTest();
  });
  tearDown(SleepAlarmStore.instance.resetForTest);

  testWidgets('renders the alarm rows and toggles a day chip', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(SleepAlarmStore.instance.load);

    await tester.pumpApp(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: SleepAddAlarmView(date: DateTime.now()),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Add Alarm'), findsOneWidget);
    expect(find.text('Bedtime'), findsOneWidget);
    expect(find.text('09:00 PM'), findsOneWidget);
    expect(find.text('05:10 AM'), findsOneWidget);
    expect(find.text('Repeat'), findsOneWidget);
    expect(find.text('M'), findsOneWidget);

    await tester.tap(find.text('M'));
    await tester.pump(const Duration(milliseconds: 200));

    expect(tester.takeException(), isNull);
    expect(find.text('M'), findsOneWidget);
  });

  testWidgets('editing seeds bed/wake times from the existing alarm', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(SleepAlarmStore.instance.load);

    final alarm = SleepAlarm(
      id: 4,
      bedHour: 22,
      bedMinute: 30,
      wakeHour: 6,
      wakeMinute: 15,
      days: const [1, 3, 5],
      enabled: false,
      vibrate: true,
    );

    await tester.pumpApp(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: SleepAddAlarmView(date: DateTime.now(), alarm: alarm),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('10:30 PM'), findsOneWidget);
    expect(find.text('06:15 AM'), findsOneWidget);
    expect(find.text('09:00 PM'), findsNothing);
  });

  testWidgets('saving a disabled alarm edit keeps it disabled and unscheduled',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    addTearDown(SleepAlarmScheduler.resetForTest);
    await tester.runAsync(SleepAlarmStore.instance.load);

    final alarm = SleepAlarm(
      id: 4,
      bedHour: 22,
      bedMinute: 30,
      wakeHour: 6,
      wakeMinute: 15,
      days: const [1, 3, 5],
      enabled: false,
      vibrate: true,
    );
    await tester.runAsync(() => SleepAlarmStore.instance.add(alarm));

    final scheduled = <SleepAlarm>[];
    final cancelled = <SleepAlarm>[];
    SleepAlarmScheduler.scheduleOverride = (a) async => scheduled.add(a);
    SleepAlarmScheduler.cancelOverride = (a) async => cancelled.add(a);

    await tester.pumpApp(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: SleepAddAlarmView(date: DateTime.now(), alarm: alarm),
      ),
    );
    await tester.pump();

    await tester.runAsync(() async {
      await tester.tap(find.text('Save'));
      await Future<void>.delayed(const Duration(milliseconds: 400));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    final stored = SleepAlarmStore.instance.alarms;
    expect(stored, hasLength(1));
    expect(stored.single.id, 4);
    expect(stored.single.bedHour, 22);
    expect(stored.single.enabled, isFalse);
    // Old schedule cancelled by the old day set; nothing rescheduled while
    // the alarm stays disabled.
    expect(cancelled.map((a) => a.id), <int>[4]);
    expect(scheduled, isEmpty);
  });
}
