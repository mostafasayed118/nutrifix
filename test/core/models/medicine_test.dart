import 'package:nutrifix/core/models/medicine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final medicine = Medicine(
    notificationIDs: [1, 2, 3],
    medicineName: 'Aspirin',
    dosage: 2,
    medicineType: 'tablet',
    interval: 8,
    startTime: '08:00',
  );

  test('toJson uses the exact wire keys', () {
    expect(medicine.toJson(), {
      'ids': [1, 2, 3],
      'name': 'Aspirin',
      'dosage': 2,
      'type': 'tablet',
      'interval': 8,
      'start': '08:00',
    });
  });

  test('fromJson round-trips every field', () {
    final parsed = Medicine.fromJson(medicine.toJson());
    expect(parsed.notificationIDs, [1, 2, 3]);
    expect(parsed.medicineName, 'Aspirin');
    expect(parsed.dosage, 2);
    expect(parsed.medicineType, 'tablet');
    expect(parsed.interval, 8);
    expect(parsed.startTime, '08:00');
  });

  test('getters return the stored values', () {
    expect(medicine.getName, 'Aspirin');
    expect(medicine.getDosage, 2);
    expect(medicine.getType, 'tablet');
    expect(medicine.getInterval, 8);
    expect(medicine.getStartTime, '08:00');
    expect(medicine.getIDs, [1, 2, 3]);
  });

  test('fromJson rejects an empty map instead of an all-null medicine', () {
    expect(() => Medicine.fromJson({}), throwsFormatException);
  });

  test('fromJson rejects a missing required field', () {
    final valid = medicine.toJson();
    for (final key in ['name', 'type', 'interval', 'start']) {
      final broken = Map<String, dynamic>.from(valid)..remove(key);
      expect(
        () => Medicine.fromJson(broken),
        throwsFormatException,
        reason: 'missing $key',
      );
    }
  });

  test('fromJson rejects wrong-typed values', () {
    final valid = medicine.toJson();
    expect(
      () => Medicine.fromJson({...valid, 'dosage': 'two'}),
      throwsFormatException,
    );
    expect(
      () => Medicine.fromJson({...valid, 'ids': 'abc'}),
      throwsFormatException,
    );
    expect(
      () => Medicine.fromJson({...valid, 'name': 7}),
      throwsFormatException,
    );
  });

  test('fromJson coerces numeric strings and doubles', () {
    final parsed = Medicine.fromJson({
      ...medicine.toJson(),
      'dosage': '5',
      'interval': 8.0,
    });
    expect(parsed.dosage, 5);
    expect(parsed.interval, 8);
  });

  test('fromJson keeps dosage and ids optional', () {
    final parsed = Medicine.fromJson({
      'name': 'Aspirin',
      'type': 'Pill',
      'interval': 8,
      'start': '08:00',
    });
    expect(parsed.dosage, isNull);
    expect(parsed.notificationIDs, isNull);
  });

  test('getters on an empty Medicine fall back instead of throwing', () {
    final empty = Medicine();
    expect(empty.getName, '');
    expect(empty.getDosage, 0);
    expect(empty.getType, 'None');
    expect(empty.getInterval, 0);
    expect(empty.getStartTime, '');
    expect(empty.getIDs, isEmpty);
  });
}
