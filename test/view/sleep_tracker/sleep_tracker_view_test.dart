import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/sleep_tracker/models/sleep_alarm.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_alarm_store.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_tracker_view.dart';

import '../../support/pump_app.dart';
import '../../support/temp_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedAppStorage('sleep_tracker_view');
  });

  setUp(() async {
    SleepAlarmStore.instance.resetForTest();
    await AppStorage().erase();
  });
  tearDown(SleepAlarmStore.instance.resetForTest);

  testWidgets('renders the stored alarm rows and an empty sleep summary', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(SleepAlarmStore.instance.load);
    await SleepAlarmStore.instance.add(
      SleepAlarm(
        id: 1,
        bedHour: 22,
        bedMinute: 0,
        wakeHour: 6,
        wakeMinute: 30,
      ),
    );

    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: SleepTrackerView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.text('Sleep Tracker'), findsOneWidget);
    expect(find.text('Today Schedule'), findsOneWidget);
    expect(find.text('Bedtime'), findsOneWidget);
    expect(find.text('8 hours | 30 minutes'), findsOneWidget);
    expect(find.text('Last Night Sleep'), findsOneWidget);
    expect(find.text('No sleep data yet'), findsOneWidget);
    expect(find.text('8h 20m'), findsNothing);
    expect(find.byType(LineChart), findsNothing);
  });

  testWidgets('today schedule skips disabled and other-weekday alarms', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(SleepAlarmStore.instance.load);
    await SleepAlarmStore.instance.add(
      SleepAlarm(
        id: 1,
        bedHour: 22,
        bedMinute: 0,
        wakeHour: 6,
        wakeMinute: 30,
        enabled: false,
      ),
    );
    final otherWeekday = DateTime.now().weekday % 7 + 1;
    await SleepAlarmStore.instance.add(
      SleepAlarm(
        id: 2,
        bedHour: 23,
        bedMinute: 0,
        wakeHour: 7,
        wakeMinute: 0,
        days: [otherWeekday],
      ),
    );

    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: SleepTrackerView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.text('Today Schedule'), findsOneWidget);
    expect(find.text('Bedtime'), findsNothing);
    expect(find.text('8 hours | 30 minutes'), findsNothing);
  });
}
