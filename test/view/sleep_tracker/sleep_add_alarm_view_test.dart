import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/sleep_tracker/sleep_add_alarm_view.dart';
import 'package:fitness_workout_app_1/view/sleep_tracker/sleep_alarm_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(SleepAlarmStore.resetForTest);
  tearDown(SleepAlarmStore.resetForTest);

  testWidgets('renders the alarm rows and toggles a day chip', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Get.reset();
    await tester.runAsync(SleepAlarmStore.load);

    await tester.pumpWidget(
      GetMaterialApp(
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
}
