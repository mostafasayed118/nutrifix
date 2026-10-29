import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/sleep_tracker/models/sleep_alarm.dart';
import 'package:fitness_workout_app_1/view/sleep_tracker/sleep_alarm_store.dart';
import 'package:fitness_workout_app_1/view/sleep_tracker/sleep_schedule_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../support/temp_storage.dart';

void main() {
  setUpAll(() async {
    await initIsolatedGetStorage('sleep_schedule_view');
  });

  setUp(() async {
    SleepAlarmStore.resetForTest();
    await GetStorage().erase();
  });

  testWidgets('renders the sleep schedule title, empty state and add control', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Get.reset();
    await tester.runAsync(SleepAlarmStore.load);

    await tester.pumpWidget(
      const GetMaterialApp(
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

    Get.reset();
    await tester.runAsync(SleepAlarmStore.load);
    await SleepAlarmStore.add(
      SleepAlarm(
        id: 1,
        bedHour: 21,
        bedMinute: 30,
        wakeHour: 5,
        wakeMinute: 10,
      ),
    );

    await tester.pumpWidget(
      const GetMaterialApp(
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
}
