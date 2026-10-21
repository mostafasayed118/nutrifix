import 'package:fitness_workout_app_1/view/photo_progress/models/progress_photo.dart';
import 'package:flutter_test/flutter_test.dart';

ProgressPhoto _photo(int id, DateTime date) {
  return ProgressPhoto(id: id, path: 'progress/photo_$id.jpg', date: date);
}

void main() {
  group('latestTwo', () {
    test('returns the two most recent photos, newest first', () {
      final photos = <ProgressPhoto>[
        _photo(1, DateTime(2026, 1, 1)),
        _photo(2, DateTime(2026, 3, 1)),
        _photo(3, DateTime(2026, 2, 1)),
      ];

      final latest = latestTwo(photos);

      expect(latest.map((photo) => photo.id), <int>[2, 3]);
    });

    test('does not mutate the input order', () {
      final photos = <ProgressPhoto>[
        _photo(1, DateTime(2026, 1, 1)),
        _photo(2, DateTime(2026, 3, 1)),
      ];

      latestTwo(photos);

      expect(photos.map((photo) => photo.id), <int>[1, 2]);
    });

    test('handles empty and single-photo lists', () {
      expect(latestTwo(<ProgressPhoto>[]), isEmpty);
      expect(
        latestTwo(<ProgressPhoto>[_photo(1, DateTime(2026, 1, 1))])
            .map((photo) => photo.id),
        <int>[1],
      );
    });
  });
}
