import 'dart:convert';

import 'package:fitness_workout_app_1/core/controller/medicine_controller.dart';
import 'package:fitness_workout_app_1/core/models/medicine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Medicine _medicine(String name, {int interval = 24}) => Medicine(
      notificationIDs: <dynamic>['1001'],
      medicineName: name,
      dosage: 5,
      medicineType: 'Bottle',
      interval: interval,
      startTime: '0800',
    );

Medicine _decoded(String json) =>
    Medicine.fromJson(jsonDecode(json) as Map<String, dynamic>);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('updateMedicineList adds the medicine and persists it', () async {
    final controller = MedicineController();
    await controller.updateMedicineList(_medicine('Aspirin'));

    expect(controller.medicines.length, 1);
    expect(controller.medicines.first.medicineName, 'Aspirin');

    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(MedicineController.storageKey)!;
    expect(stored.length, 1);
    expect(_decoded(stored.first).medicineName, 'Aspirin');
    expect(_decoded(stored.first).interval, 24);
  });

  test('updateMedicineList keeps the earlier persisted medicines', () async {
    final controller = MedicineController();
    await controller.updateMedicineList(_medicine('Aspirin'));
    await controller.updateMedicineList(_medicine('Ibuprofen'));

    expect(controller.medicines.length, 2);

    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(MedicineController.storageKey)!;
    expect(stored.length, 2);
  });

  test('load restores the persisted medicines', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(MedicineController.storageKey, [
      jsonEncode(_medicine('Aspirin').toJson()),
      jsonEncode(_medicine('Ibuprofen').toJson()),
    ]);

    final controller = MedicineController();
    await controller.load();

    expect(controller.medicines.length, 2);
    expect(controller.medicines.first.medicineName, 'Aspirin');
    expect(controller.medicines.last.medicineName, 'Ibuprofen');
  });

  test('makeMedicineList is an alias of load', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(MedicineController.storageKey, [
      jsonEncode(_medicine('Aspirin').toJson()),
    ]);

    final controller = MedicineController();
    await controller.makeMedicineList();

    expect(controller.medicines.length, 1);
    expect(controller.medicines.first.medicineName, 'Aspirin');
  });

  test('load keeps an empty list when nothing was persisted', () async {
    final controller = MedicineController();
    await controller.load();

    expect(controller.medicines, isEmpty);
  });

  test('removeMedicine drops the medicine and rewrites the persisted list',
      () async {
    final controller = MedicineController();
    await controller.updateMedicineList(_medicine('Aspirin'));
    await controller.updateMedicineList(_medicine('Ibuprofen'));

    await controller.removeMedicine(_medicine('Aspirin'));

    expect(controller.medicines.length, 1);
    expect(controller.medicines.first.medicineName, 'Ibuprofen');

    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(MedicineController.storageKey)!;
    expect(stored.length, 1);
    expect(_decoded(stored.first).medicineName, 'Ibuprofen');
  });
}
