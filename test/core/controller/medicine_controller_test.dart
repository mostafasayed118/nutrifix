import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/controller/medicine_controller.dart';
import 'package:nutrifix/core/models/medicine.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

class _FailingPreferencesStore extends InMemorySharedPreferencesStore {
  _FailingPreferencesStore() : super.empty();

  bool failWrites = false;

  @override
  Future<bool> setValue(String valueType, String key, Object value) async {
    if (failWrites) {
      return false;
    }
    return super.setValue(valueType, key, value);
  }
}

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

MedicineController newController() {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  return container.read(medicineProvider.notifier);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('updateMedicineList adds the medicine and persists it', () async {
    final controller = newController();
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
    final controller = newController();
    await controller.updateMedicineList(_medicine('Aspirin'));
    await controller.updateMedicineList(_medicine('Ibuprofen'));

    expect(controller.medicines.length, 2);

    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(MedicineController.storageKey)!;
    expect(stored.length, 2);
  });

  group('when the platform rejects writes', () {
    late _FailingPreferencesStore store;

    setUp(() {
      store = _FailingPreferencesStore();
      SharedPreferencesStorePlatform.instance = store;
      SharedPreferences.resetStatic();
    });

    tearDown(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
    });

    test('a rejected save leaves memory untouched', () async {
      store.failWrites = true;
      final controller = newController();

      expect(
        await controller.updateMedicineList(_medicine('Aspirin')),
        isFalse,
      );
      expect(controller.medicines, isEmpty);
    });

    test('a rejected delete keeps the medicine in memory and storage',
        () async {
      final controller = newController();
      expect(
        await controller.updateMedicineList(_medicine('Aspirin')),
        isTrue,
      );

      store.failWrites = true;
      expect(
        await controller.removeMedicine(_medicine('Aspirin')),
        isFalse,
      );
      expect(controller.medicines.single.medicineName, 'Aspirin');

      final stored = await store.getAll();
      final saved =
          stored['flutter.${MedicineController.storageKey}'] as List<Object?>;
      expect(saved, hasLength(1));
    });
  });

  test('concurrent saves keep both medicines', () async {
    final controller = newController();

    final results = await Future.wait([
      controller.updateMedicineList(_medicine('Aspirin')),
      controller.updateMedicineList(_medicine('Ibuprofen')),
    ]);

    expect(results, everyElement(isTrue));
    expect(
      controller.medicines.map((medicine) => medicine.medicineName),
      containsAll(<String>['Aspirin', 'Ibuprofen']),
    );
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

    final controller = newController();
    await controller.load();

    expect(controller.medicines.length, 2);
    expect(controller.medicines.first.medicineName, 'Aspirin');
    expect(controller.medicines.last.medicineName, 'Ibuprofen');
  });

  test('load skips a corrupt entry, keeps the valid one and sanitizes storage',
      () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(MedicineController.storageKey, <String>[
      '{not valid json',
      jsonEncode(_medicine('Aspirin').toJson()),
    ]);

    final controller = newController();
    await controller.load();

    expect(controller.medicines.length, 1);
    expect(controller.medicines.single.medicineName, 'Aspirin');

    final stored = prefs.getStringList(MedicineController.storageKey)!;
    expect(stored.length, 1);
    expect(_decoded(stored.single).medicineName, 'Aspirin');
  });

  test('makeMedicineList is an alias of load', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(MedicineController.storageKey, [
      jsonEncode(_medicine('Aspirin').toJson()),
    ]);

    final controller = newController();
    await controller.makeMedicineList();

    expect(controller.medicines.length, 1);
    expect(controller.medicines.first.medicineName, 'Aspirin');
  });

  test('load keeps an empty list when nothing was persisted', () async {
    final controller = newController();
    await controller.load();

    expect(controller.medicines, isEmpty);
  });

  test('removeMedicine drops the medicine and rewrites the persisted list',
      () async {
    final controller = newController();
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

  test('removeMedicine keeps cancelling the remaining ids after a failure',
      () async {
    final controller = newController();
    final Medicine medicine = Medicine(
      notificationIDs: <dynamic>['1', '2', '3'],
      medicineName: 'Aspirin',
      dosage: 5,
      medicineType: 'Bottle',
      interval: 8,
      startTime: '0800',
    );
    await controller.updateMedicineList(medicine);

    final List<int> attempted = <int>[];
    MedicineController.cancelNotification = (int id) async {
      attempted.add(id);
      if (id == 1) {
        throw Exception('platform channel failed');
      }
    };
    addTearDown(MedicineController.resetNotificationCanceller);

    await controller.removeMedicine(medicine);

    expect(attempted, <int>[1, 2, 3]);
    expect(controller.medicines, isEmpty);

    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(MedicineController.storageKey)!;
    expect(stored, isEmpty);
  });

  test('removing a medicine clears it from skipped reschedule names', () async {
    final controller = newController();
    await controller.updateMedicineList(_medicine('Aspirin'));
    controller.setSkippedRescheduleNames(<String>['Aspirin', 'Ibuprofen']);

    await controller.removeMedicine(_medicine('Aspirin'));

    expect(controller.skippedRescheduleNames, <String>['Ibuprofen']);
  });

  test('delete cancels exactly floor(24 / interval) alarms', () async {
    for (final entry in <(int, int)>[
      (6, 4),
      (8, 3),
      (12, 2),
      (24, 1),
    ]) {
      final interval = entry.$1;
      final expectedCount = entry.$2;
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final controller = newController();
      final ids = List<int>.generate(expectedCount + 2, (index) => 100 + index);
      final medicine = Medicine(
        notificationIDs: ids.map((id) => id.toString()).toList(),
        medicineName: 'Med $interval',
        dosage: 5,
        medicineType: 'Bottle',
        interval: interval,
        startTime: '0800',
      );
      await controller.updateMedicineList(medicine);
      final cancelled = <int>[];
      MedicineController.cancelNotification = (int id) async {
        cancelled.add(id);
      };

      await controller.removeMedicine(medicine);

      expect(cancelled, ids.take(expectedCount).toList(),
          reason: 'interval $interval');
      MedicineController.resetNotificationCanceller();
    }
  });

  test('updateMedicine replaces the stored entry matched by original name',
      () async {
    final controller = newController();
    final original = _medicine('Aspirin');
    await controller.updateMedicineList(original);
    await controller.updateMedicineList(_medicine('Ibuprofen'));

    final updated = Medicine(
      notificationIDs: <dynamic>['2002', '2003'],
      medicineName: 'Aspirin Forte',
      dosage: 10,
      medicineType: 'Pill',
      interval: 12,
      startTime: '0900',
    );
    final saved = await controller.updateMedicine(original, updated);

    expect(saved, isTrue);
    expect(controller.medicines, hasLength(2));
    expect(controller.medicines.first.medicineName, 'Aspirin Forte');
    expect(controller.medicines.first.interval, 12);
    expect(controller.medicines.last.medicineName, 'Ibuprofen');

    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(MedicineController.storageKey)!;
    expect(stored, hasLength(2));
    expect(_decoded(stored.first).medicineName, 'Aspirin Forte');
    expect(_decoded(stored.first).startTime, '0900');
    expect(_decoded(stored.last).medicineName, 'Ibuprofen');
  });

  test('updateMedicine renames the skipped-reschedule entry too', () async {
    final controller = newController();
    final original = _medicine('Aspirin');
    await controller.updateMedicineList(original);
    controller.setSkippedRescheduleNames(<String>['Aspirin']);

    final updated = Medicine(
      notificationIDs: <dynamic>['1001'],
      medicineName: 'Aspirin Forte',
      dosage: 5,
      medicineType: 'Bottle',
      interval: 24,
      startTime: '0800',
    );
    expect(await controller.updateMedicine(original, updated), isTrue);
    expect(controller.skippedRescheduleNames, <String>['Aspirin Forte']);
  });

  test('updateMedicine throws not-found and keeps state when name is unknown',
      () async {
    // P30 strict rule: updating a missing entry fails loudly instead of
    // returning false silently. State and storage stay untouched.
    final controller = newController();
    await controller.updateMedicineList(_medicine('Aspirin'));

    await expectLater(
      controller.updateMedicine(
        _medicine('Ghost'),
        _medicine('Ghost Forte'),
      ),
      throwsA(isA<MedicineNotFoundException>()),
    );

    expect(controller.medicines, hasLength(1));
    expect(controller.medicines.first.medicineName, 'Aspirin');
  });

  test('updateMedicineList throws on a duplicate name and keeps the list',
      () async {
    // P30 strict rule: adding a medicine whose name already exists is
    // rejected loudly; the stored entry is unchanged and nothing is
    // appended. Matching is exact, like the rest of this controller.
    final controller = newController();
    await controller.updateMedicineList(_medicine('Aspirin'));

    await expectLater(
      controller.updateMedicineList(_medicine('Aspirin')),
      throwsA(isA<MedicineAlreadyExistsException>()),
    );

    expect(controller.medicines, hasLength(1));
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(MedicineController.storageKey)!;
    expect(stored, hasLength(1));
    expect(_decoded(stored.first).medicineName, 'Aspirin');
  });

  test('updateMedicine leaves memory and storage untouched on write failure',
      () async {
    final store = _FailingPreferencesStore();
    SharedPreferencesStorePlatform.instance = store;
    SharedPreferences.resetStatic();
    addTearDown(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
    });

    final controller = newController();
    final original = _medicine('Aspirin');
    expect(await controller.updateMedicineList(original), isTrue);

    store.failWrites = true;
    final saved = await controller.updateMedicine(
      original,
      _medicine('Aspirin Forte'),
    );

    expect(saved, isFalse);
    expect(controller.medicines.single.medicineName, 'Aspirin');
    final stored = await store.getAll();
    final savedList =
        stored['flutter.${MedicineController.storageKey}'] as List<Object?>;
    expect(savedList, hasLength(1));
    expect(
      _decoded(savedList.single.toString()).medicineName,
      'Aspirin',
    );
  });

  // P34 unified corrupted-container policy: discard the corrupted
  // container, log it, and start empty. The next successful write
  // replaces it with the clean shape.
  test('load discards a corrupt container and starts empty', () async {
    final controller = newController();
    await controller.updateMedicineList(_medicine('Aspirin'));
    expect(controller.medicines, hasLength(1));

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(MedicineController.storageKey, 'not-a-list');
    await controller.load();

    expect(controller.medicines, isEmpty);
  });

  test('add discards a corrupt container and persists the clean list',
      () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(MedicineController.storageKey, 'not-a-list');
    final controller = newController();

    expect(await controller.updateMedicineList(_medicine('Aspirin')), isTrue);
    expect(controller.medicines.single.medicineName, 'Aspirin');

    final stored = prefs.getStringList(MedicineController.storageKey)!;
    expect(stored, hasLength(1));
    expect(_decoded(stored.first).medicineName, 'Aspirin');
  });
}
