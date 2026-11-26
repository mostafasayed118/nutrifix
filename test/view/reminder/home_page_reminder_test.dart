import 'package:fitness_workout_app_1/app/composition/app_dependencies.dart';
import 'package:fitness_workout_app_1/core/controller/medicine_controller.dart';
import 'package:fitness_workout_app_1/core/models/medicine.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/reminder/home_page_reminder.dart';
import 'package:fitness_workout_app_1/view/reminder/medicine_reminder_scheduler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

Medicine _medicine(String name) {
  return Medicine(
    notificationIDs: <String>['1', '2', '3'],
    medicineName: name,
    dosage: 0,
    medicineType: 'None',
    interval: 8,
    startTime: '0830',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.UTC);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    Get.reset();
    registerAppDependencies();
    Get.find<MedicineController>().medicines.assignAll(<Medicine>[
      _medicine('Aspirin'),
    ]);
  });

  tearDown(MedicineReminderScheduler.resetForTest);

  Widget app() {
    return const MaterialApp(
      locale: Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: [Locale('en'), Locale('ar')],
      home: HomePageReminder(),
    );
  }

  testWidgets('shows the skipped-medicines banner when exact alarms are off',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    MedicineReminderScheduler.canScheduleExact = () async => false;
    MedicineReminderScheduler.scheduleAlarm = ({
      required int id,
      required String title,
      required String body,
      required tz.TZDateTime scheduledDate,
      required AndroidNotificationDetails details,
      required AndroidScheduleMode mode,
    }) async {
      fail('no alarm may be scheduled without exact-alarm permission');
    };

    final controller = Get.find<MedicineController>();
    expect(controller.medicines, hasLength(1));

    await tester.pumpWidget(app());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(controller.medicines, hasLength(1));
    expect(controller.skippedRescheduleNames, <String>['Aspirin']);

    expect(tester.takeException(), isNull);
    expect(
      find.text(
        'Reminders for Aspirin were not scheduled because exact alarms are off. '
        'Enable exact alarms in settings.',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
      'hides the banner when permission is granted and reschedule works',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    MedicineReminderScheduler.canScheduleExact = () async => true;
    MedicineReminderScheduler.scheduleAlarm = ({
      required int id,
      required String title,
      required String body,
      required tz.TZDateTime scheduledDate,
      required AndroidNotificationDetails details,
      required AndroidScheduleMode mode,
    }) async {};

    await tester.pumpWidget(app());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.textContaining('were not scheduled'), findsNothing);
  });
}
