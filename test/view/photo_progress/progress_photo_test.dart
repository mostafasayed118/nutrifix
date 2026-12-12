import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/view/photo_progress/models/progress_photo.dart';
import 'package:nutrifix/view/photo_progress/progress_photo_repository.dart';
import 'package:nutrifix/view/photo_progress/progress_photo_store.dart';

import '../../support/temp_storage.dart';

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

  group('ProgressPhoto.fromJson strictness', () {
    setUpAll(() => initIsolatedAppStorage('progress_photo'));

    setUp(() async {
      ProgressPhotoStore.instance.resetForTest();
      await AppStorage().erase();
    });

    test('keeps a legacy payload with no label', () {
      final parsed = ProgressPhoto.fromJson({
        'id': 7,
        'path': 'photos/7.jpg',
        'date': '2026-01-02T03:04:05.000',
      });

      expect(parsed.id, 7);
      expect(parsed.label, '');
    });

    test('normalizes numeric ids from older JSON', () {
      const base = {
        'path': 'photos/7.jpg',
        'date': '2026-01-02T03:04:05.000',
      };

      expect(ProgressPhoto.fromJson({...base, 'id': '7'}).id, 7);
      expect(ProgressPhoto.fromJson({...base, 'id': 7.0}).id, 7);
    });

    test('rejects malformed payloads', () {
      const valid = {
        'id': 1,
        'path': 'photos/1.jpg',
        'date': '2026-01-02T03:04:05.000',
      };

      expect(() => ProgressPhoto.fromJson({}), throwsFormatException);
      expect(
        () => ProgressPhoto.fromJson({...valid}..remove('path')),
        throwsFormatException,
      );
      expect(
        () => ProgressPhoto.fromJson({...valid, 'id': 'one'}),
        throwsFormatException,
      );
      expect(
        () => ProgressPhoto.fromJson({...valid, 'date': 'not-a-date'}),
        throwsFormatException,
      );
      expect(
        () => ProgressPhoto.fromJson({...valid, 'label': 3}),
        throwsFormatException,
      );
    });

    test('the store keeps valid legacy entries and drops malformed ones',
        () async {
      await AppStorage().write(ProgressPhotoRepository.defaultStorageKey, [
        {'id': '1', 'path': 'a.jpg', 'date': '2026-01-01T00:00:00.000'},
        {'id': 2, 'path': 'b.jpg'},
        {
          'id': 3,
          'path': 'c.jpg',
          'date': '2026-01-03T00:00:00.000',
          'label': 'ok',
        },
      ]);

      await ProgressPhotoStore.instance.load();

      expect(
          ProgressPhotoStore.instance.photos.map((photo) => photo.id), [1, 3]);
    });
  });
}
