import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/core/controller/medicine_controller.dart';
import 'package:nutrifix/core/models/medicine.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/reminder/home_page_reminder.dart';
import 'package:nutrifix/view/reminder/medicine_reminder_scheduler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../../support/pump_app.dart';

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

  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    Get.reset();
    registerAppDependencies();
    container = ProviderContainer();
    addTearDown(container.dispose);
    // Await the startup load so it cannot erase the seeded list afterwards.
    await container.read(medicineProvider.notifier).load();
    container.read(medicineProvider.notifier).setMedicines(<Medicine>[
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

    final controller = container.read(medicineProvider.notifier);
    expect(controller.medicines, hasLength(1));

    await tester.pumpApp(app(), container: container);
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

    await tester.pumpApp(app(), container: container);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.textContaining('were not scheduled'), findsNothing);
  });
}
