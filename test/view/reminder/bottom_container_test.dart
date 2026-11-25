import 'package:fitness_workout_app_1/core/controller/medicine_controller.dart';
import 'package:fitness_workout_app_1/core/models/medicine.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/widget/bottom_container.dart';
import 'package:fitness_workout_app_1/widget/medicine_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    Get.reset();
    Get.put(MedicineController());
  });

  tearDown(Get.reset);

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: Scaffold(body: BottomContainer()),
      ),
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
    Get.find<MedicineController>().medicines.add(
          Medicine(
            notificationIDs: const <int>[1],
            medicineName: 'Vitamin C',
            dosage: 500,
            medicineType: 'None',
            interval: 8,
            startTime: '0800',
          ),
        );

    await pump(tester);

    expect(find.text(AppStrings.noMedicine), findsNothing);
    expect(find.byType(GridView), findsOneWidget);
    expect(find.byType(MedicineCard), findsOneWidget);
  });
}
