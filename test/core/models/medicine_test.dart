import 'package:fitness_workout_app_1/core/models/medicine.dart';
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

  test('nullable fields round-trip as null', () {
    final empty = Medicine.fromJson({});
    expect(empty.notificationIDs, isNull);
    expect(empty.medicineName, isNull);
    expect(empty.dosage, isNull);
    expect(empty.medicineType, isNull);
    expect(empty.interval, isNull);
    expect(empty.startTime, isNull);
    expect(empty.toJson(), {
      'ids': null,
      'name': null,
      'dosage': null,
      'type': null,
      'interval': null,
      'start': null,
    });
  });
}
