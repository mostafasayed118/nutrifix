import 'package:nutrifix/core/controller/medicine_controller.dart';
import 'package:nutrifix/core/models/medicine.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/bottom_container.dart';
import 'package:nutrifix/widget/medicine_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../support/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    container = ProviderContainer();
    addTearDown(container.dispose);
    // Await the startup load so it cannot erase the seeded list afterwards.
    await container.read(medicineProvider.notifier).load();
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: Scaffold(body: BottomContainer()),
      ),
      container: container,
    );
    await tester.pump();
  }

  testWidgets('shows only the empty state when there are no medicines', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text(AppStrings.noMedicine), findsOneWidget);
    expect(find.byType(GridView), findsNothing);
    expect(find.byType(MedicineCard), findsNothing);
  });

  testWidgets('shows only the grid when medicines exist', (tester) async {
    container.read(medicineProvider.notifier).setMedicines(<Medicine>[
      Medicine(
        notificationIDs: const <int>[1],
        medicineName: 'Vitamin C',
        dosage: 500,
        medicineType: 'None',
        interval: 8,
        startTime: '0800',
      ),
    ]);

    await pump(tester);

    expect(find.text(AppStrings.noMedicine), findsNothing);
    expect(find.byType(GridView), findsOneWidget);
    expect(find.byType(MedicineCard), findsOneWidget);
  });
}
