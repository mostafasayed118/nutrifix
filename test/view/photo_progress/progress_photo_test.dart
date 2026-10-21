import 'package:fitness_workout_app_1/view/photo_progress/models/progress_photo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProgressPhoto', () {
    test('toJson/fromJson round-trips every field', () {
      final photo = ProgressPhoto(
        id: 7,
        path: 'progress/photo_7.jpg',
        date: DateTime(2026, 3, 14, 9, 26, 53),
        label: 'Side',
      );

      final parsed = ProgressPhoto.fromJson(photo.toJson());

      expect(parsed.id, 7);
      expect(parsed.path, 'progress/photo_7.jpg');
      expect(parsed.date, DateTime(2026, 3, 14, 9, 26, 53));
      expect(parsed.label, 'Side');
    });

    test('date is serialized as ISO-8601 and parsed back', () {
      final date = DateTime(2026, 10, 21, 18, 5, 4);
      final photo = ProgressPhoto(id: 1, path: 'photo_1.jpg', date: date);

      expect(photo.toJson()['date'], '2026-10-21T18:05:04.000');
      expect(
        ProgressPhoto.fromJson(photo.toJson()).date,
        date,
      );
    });

    test('label is optional and defaults to empty', () {
      final photo = ProgressPhoto(
        id: 1,
        path: 'photo_1.jpg',
        date: DateTime(2026, 1, 1),
      );

      expect(photo.label, isEmpty);
      expect(
        ProgressPhoto.fromJson({
          'id': 1,
          'path': 'photo_1.jpg',
          'date': '2026-01-01T00:00:00.000',
        }).label,
        isEmpty,
      );
    });
  });
}
