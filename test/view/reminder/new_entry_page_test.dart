import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/core/controller/medicine_controller.dart';
import 'package:nutrifix/core/models/medicine_type.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/notification/local_notification_service.dart';
import 'package:nutrifix/view/reminder/medicine_reminder_scheduler.dart';
import 'package:nutrifix/view/reminder/new_entry/new_entry_controller.dart';
import 'package:nutrifix/view/reminder/new_entry/new_entry_page.dart';
import 'package:nutrifix/widget/medicine_type_column.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../support/temp_storage.dart';
import '../../support/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedGetStorage('new_entry_page');
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.UTC);
  });

  late ProviderContainer container;

  setUp(() async {
    LocalNotificationService.requestPermissionOverride = null;
    SharedPreferences.setMockInitialValues(<String, Object>{});
    Get.reset();
    registerAppDependencies();
    container = ProviderContainer();
    addTearDown(container.dispose);
    // Load in the real zone, like the app does at start, so the notifier's
    // write queue is empty before the test drives the form.
    await container.read(medicineProvider.notifier).load();
  });

  tearDown(() {
    MedicineReminderScheduler.resetForTest();
    LocalNotificationService.requestPermissionOverride = null;
  });

  testWidgets('renders the new medicine entry form', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: NewEntryPage(),
      ),
      container: container,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.text('Medicine Name *'), findsOneWidget);
    expect(find.text('Medicine Type'), findsOneWidget);
    expect(find.text('Bottle'), findsOneWidget);
    expect(find.text('Confirm'), findsOneWidget);
  });

  testWidgets('starts with no medicine type selected and selects on tap', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: NewEntryPage(),
      ),
      container: container,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    List<MedicineTypeColumn> columns() => tester
        .widgetList<MedicineTypeColumn>(find.byType(MedicineTypeColumn))
        .toList();

    expect(columns(), hasLength(4));
    expect(columns().every((column) => !column.isSelected), isTrue);
    expect(
      Get.find<NewEntryController>().selectedMedicineType.value,
      MedicineType.None,
    );

    await tester.tap(find.text('Pill'));
    await tester.pump();

    final selected = columns().where((column) => column.isSelected).toList();
    expect(selected, hasLength(1));
    expect(selected.single.medicineType, MedicineType.Pill);
    expect(
      Get.find<NewEntryController>().selectedMedicineType.value,
      MedicineType.Pill,
    );
  });

  testWidgets('exact-alarm denial saves and schedules nothing', (tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final medicineController = container.read(medicineProvider.notifier);
    final newEntryController = Get.find<NewEntryController>()
      ..updateInterval(8)
      ..updateTime('0830');

    var scheduleCalls = 0;
    MedicineReminderScheduler.canScheduleExact = () async => false;
    MedicineReminderScheduler.requestExactAlarms = () async => false;
    MedicineReminderScheduler.scheduleAlarm = ({
      required int id,
      required String title,
      required String body,
      required tz.TZDateTime scheduledDate,
      required AndroidNotificationDetails details,
      required AndroidScheduleMode mode,
    }) async {
      scheduleCalls++;
    };

    await tester.pumpApp(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: NewEntryPage(),
      ),
      container: container,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.enterText(find.byType(TextFormField).first, 'Aspirin');
    await tester.pump();
    await tester.ensureVisible(find.text(AppStrings.confirm));
    await tester.tap(find.text(AppStrings.confirm));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(newEntryController.selectedInterval.value, 8);
    expect(medicineController.medicines, isEmpty);
    expect(scheduleCalls, 0);
    expect(
      find.text(
        'Enable exact alarms in settings to receive medicine reminders on time.',
      ),
      findsOneWidget,
    );
    expect(
      find.text('Enable notifications in settings to receive reminders'),
      findsNothing,
    );
  });

  testWidgets('a scheduling failure removes the saved medicine again', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final medicineController = container.read(medicineProvider.notifier);
    Get.find<NewEntryController>()
      ..updateInterval(8)
      ..updateTime('0830');

    MedicineReminderScheduler.canScheduleExact = () async => true;
    MedicineReminderScheduler.scheduleAlarm = ({
      required int id,
      required String title,
      required String body,
      required tz.TZDateTime scheduledDate,
      required AndroidNotificationDetails details,
      required AndroidScheduleMode mode,
    }) async {
      throw StateError('schedule failed');
    };
    LocalNotificationService.requestPermissionOverride = () async => true;

    await tester.pumpApp(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: NewEntryPage(),
      ),
      container: container,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.enterText(find.byType(TextFormField).first, 'Aspirin');
    await tester.pump();
    await tester.ensureVisible(find.text(AppStrings.confirm));
    // The save and rollback await real SharedPreferences I/O.
    await tester.runAsync(() async {
      await tester.tap(find.text(AppStrings.confirm));
      await Future<void>.delayed(const Duration(milliseconds: 800));
    });
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(medicineController.medicines, isEmpty);
    expect(find.text('Could not schedule reminder'), findsOneWidget);
  });
}
