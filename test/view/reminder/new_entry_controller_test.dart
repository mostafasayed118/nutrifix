import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/models/errors.dart';
import 'package:nutrifix/core/models/medicine_type.dart';
import 'package:nutrifix/view/reminder/new_entry/new_entry_controller.dart';

void main() {
  group('NewEntryController', () {
    late ProviderContainer container;
    late NewEntryController controller;

    setUp(() {
      container = ProviderContainer();
      addTearDown(container.dispose);
      controller = container.read(newEntryProvider.notifier);
    });

    NewEntryState state() => container.read(newEntryProvider);

    test('starts with an unset selection and no error', () {
      expect(state().selectedMedicineType, MedicineType.None);
      expect(state().selectedInterval, 0);
      expect(state().selectedTimeOfDay, 'none');
      expect(state().error, isNull);
    });

    test('submitError records the last validation error', () {
      controller.submitError(EntryError.nameDuplicate);

      expect(state().error, EntryError.nameDuplicate);

      controller.submitError(EntryError.none);

      expect(state().error, EntryError.none);
    });

    test('clearError drops the recorded error', () {
      controller.submitError(EntryError.interval);

      controller.clearError();

      expect(state().error, isNull);
    });

    test('updateInterval stores the chosen interval', () {
      controller.updateInterval(12);

      expect(state().selectedInterval, 12);

      controller.updateInterval(24);

      expect(state().selectedInterval, 24);
    });

    test('updateTime stores the chosen time of day', () {
      controller.updateTime('0830');

      expect(state().selectedTimeOfDay, '0830');
    });

    test('updateSelectedMedicine toggles a reselected type off', () {
      controller.updateSelectedMedicine(MedicineType.Bottle);

      expect(state().selectedMedicineType, MedicineType.Bottle);

      controller.updateSelectedMedicine(MedicineType.Bottle);

      expect(state().selectedMedicineType, MedicineType.None);

      controller.updateSelectedMedicine(MedicineType.Pill);

      expect(state().selectedMedicineType, MedicineType.Pill);

      controller.updateSelectedMedicine(MedicineType.Syringe);

      expect(state().selectedMedicineType, MedicineType.Syringe);
      expect(state().selectedInterval, 0);
      expect(state().selectedTimeOfDay, 'none');
    });
  });
}
