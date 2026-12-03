import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/core/models/medicine.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/medicine_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/temp_storage.dart';
import '../support/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedGetStorage('medicine_card');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    Get.reset();
    registerAppDependencies();
    await GetStorage().erase();
  });

  testWidgets('renders the medicine name and reminder interval', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    final medicine = Medicine(
      notificationIDs: <dynamic>[1],
      medicineName: 'Aspirin',
      dosage: 1,
      medicineType: 'Bottle',
      startTime: '0800',
      interval: 24,
    );

    await tester.pumpApp(
      GetMaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: Scaffold(body: MedicineCard(medicine: medicine)),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(MedicineCard), findsOneWidget);
    expect(find.text('Aspirin'), findsOneWidget);
    expect(find.text(l10n.reminderEveryNHour('24')), findsOneWidget);
  });
}
