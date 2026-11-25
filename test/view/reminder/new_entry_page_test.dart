import 'package:fitness_workout_app_1/app/composition/app_dependencies.dart';
import 'package:fitness_workout_app_1/core/controller/medicine_controller.dart';
import 'package:fitness_workout_app_1/core/models/medicine_type.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/reminder/new_entry/new_entry_controller.dart';
import 'package:fitness_workout_app_1/view/reminder/new_entry/new_entry_page.dart';
import 'package:fitness_workout_app_1/widget/medicine_type_column.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('renders the new medicine entry form', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    Get.reset();
    registerAppDependencies();
    Get.put(MedicineController());

    await tester.pumpWidget(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: NewEntryPage(),
      ),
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

    SharedPreferences.setMockInitialValues({});
    Get.reset();
    registerAppDependencies();
    Get.put(MedicineController());

    await tester.pumpWidget(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: NewEntryPage(),
      ),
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
}
