import 'package:nutrifix/core/models/errors.dart';
import 'package:nutrifix/core/models/medicine_type.dart';
import 'package:nutrifix/view/reminder/new_entry/new_entry_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  group('NewEntryController', () {
    late NewEntryController controller;

    setUp(() {
      Get.reset();
      controller = NewEntryController();
    });

    test('starts with an unset selection and no error', () {
      expect(controller.selectedMedicineType.value, MedicineType.None);
      expect(controller.selectedInterval.value, 0);
      expect(controller.selectedTimeOfDay.value, 'none');
      expect(controller.error.value, isNull);
    });

    test('submitError records the last validation error', () {
      controller.submitError(EntryError.nameDuplicate);

      expect(controller.error.value, EntryError.nameDuplicate);

      controller.submitError(EntryError.none);

      expect(controller.error.value, EntryError.none);
    });

    test('updateInterval stores the chosen interval', () {
      controller.updateInterval(12);

      expect(controller.selectedInterval.value, 12);

      controller.updateInterval(24);

      expect(controller.selectedInterval.value, 24);
    });

    test('updateTime stores the chosen time of day', () {
      controller.updateTime('0830');

      expect(controller.selectedTimeOfDay.value, '0830');
    });

    test('updateSelectedMedicine toggles a reselected type off', () {
      controller.updateSelectedMedicine(MedicineType.Bottle);

      expect(controller.selectedMedicineType.value, MedicineType.Bottle);

      controller.updateSelectedMedicine(MedicineType.Bottle);

      expect(controller.selectedMedicineType.value, MedicineType.None);

      controller.updateSelectedMedicine(MedicineType.Pill);

      expect(controller.selectedMedicineType.value, MedicineType.Pill);

      controller.updateSelectedMedicine(MedicineType.Syringe);

      expect(controller.selectedMedicineType.value, MedicineType.Syringe);
      expect(controller.selectedInterval.value, 0);
      expect(controller.selectedTimeOfDay.value, 'none');
    });
  });
}
