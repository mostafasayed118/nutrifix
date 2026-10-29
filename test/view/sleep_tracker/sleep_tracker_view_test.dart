import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/sleep_tracker/models/sleep_alarm.dart';
import 'package:fitness_workout_app_1/view/sleep_tracker/sleep_alarm_store.dart';
import 'package:fitness_workout_app_1/view/sleep_tracker/sleep_tracker_view.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../support/temp_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedGetStorage('sleep_tracker_view');
  });

  setUp(() async {
    SleepAlarmStore.resetForTest();
    await GetStorage().erase();
  });
  tearDown(SleepAlarmStore.resetForTest);

  testWidgets('renders the stored alarm rows and an empty sleep summary', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Get.reset();
    await tester.runAsync(SleepAlarmStore.load);
    await SleepAlarmStore.add(
      SleepAlarm(
        id: 1,
        bedHour: 22,
        bedMinute: 0,
        wakeHour: 6,
        wakeMinute: 30,
      ),
    );

    await tester.pumpWidget(
      const GetMaterialApp(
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
}
