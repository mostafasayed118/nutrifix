import 'package:fitness_workout_app_1/view/photo_progress/models/progress_photo.dart';
import 'package:fitness_workout_app_1/view/photo_progress/progress_photo_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';

import '../../support/temp_storage.dart';

ProgressPhoto _photo(int id, {String label = ''}) {
  return ProgressPhoto(
    id: id,
    path: 'progress/photo_$id.jpg',
    date: DateTime(2026, 1, id),
    label: label,
  );
}

void main() {
  setUpAll(() async {
    await initIsolatedGetStorage('progress_photo_store');
  });

  setUp(() async {
    ProgressPhotoStore.resetForTest();
    await GetStorage().erase();
  });
  tearDown(ProgressPhotoStore.resetForTest);

  group('ProgressPhotoStore', () {
    test('nextId starts at 1 and advances past the highest id', () async {
      await ProgressPhotoStore.load();
      expect(ProgressPhotoStore.nextId, 1);

      await ProgressPhotoStore.add(_photo(ProgressPhotoStore.nextId));
      expect(ProgressPhotoStore.nextId, 2);

      await ProgressPhotoStore.add(_photo(10));
      expect(ProgressPhotoStore.nextId, 11);
    });

    test('a corrupt stored item is skipped without blocking valid entries',
        () async {
      await GetStorage().write(ProgressPhotoStore.storageKey, <Object>[
        <String, Object>{'id': 'broken'},
        <String, Object>{
          'id': 2,
          'path': 'progress/2.jpg',
          'date': '2026-01-02',
          'label': '',
        },
      ]);

      await ProgressPhotoStore.load();

      expect(ProgressPhotoStore.photos.map((photo) => photo.id), <int>[2]);
      expect(ProgressPhotoStore.nextId, 3);
    });

    test('add and remove keep the in-memory list in sync', () async {
      await ProgressPhotoStore.load();
      await ProgressPhotoStore.add(_photo(1, label: 'Front'));
      await ProgressPhotoStore.add(_photo(2));

      expect(
        ProgressPhotoStore.photos.map((photo) => photo.id),
        <int>[1, 2],
      );
      expect(ProgressPhotoStore.photos.first.label, 'Front');

      await ProgressPhotoStore.remove(1);

      expect(ProgressPhotoStore.photos.single.id, 2);
    });

    test('removing a missing id leaves the list unchanged', () async {
      await ProgressPhotoStore.load();
      await ProgressPhotoStore.add(_photo(1));

      await ProgressPhotoStore.remove(99);

      expect(ProgressPhotoStore.photos.single.id, 1);
    });

    test('a failed write restores the list and nextId and rethrows', () async {
      await ProgressPhotoStore.load();
      await ProgressPhotoStore.add(_photo(1, label: 'Front'));

      ProgressPhotoStore.writeOverride = (key, value) async {
        // Mirrors `GetStorage.write`: the container map is filled before the
        // flush can fail.
        GetStorage().writeInMemory(key, value);
        throw StateError('write failed');
      };

      void expectSeededStorage() {
        final stored = GetStorage().read<List>(ProgressPhotoStore.storageKey);
        expect(stored, hasLength(1));
        expect((stored!.single as Map)['label'], 'Front');
      }

      await expectLater(
        ProgressPhotoStore.add(_photo(2)),
        throwsStateError,
      );
      expect(ProgressPhotoStore.photos.map((photo) => photo.id), <int>[1]);
      expect(ProgressPhotoStore.nextId, 2);
      expectSeededStorage();

      await expectLater(
        ProgressPhotoStore.remove(1),
        throwsStateError,
      );
      expect(ProgressPhotoStore.photos.single.label, 'Front');
      expect(ProgressPhotoStore.nextId, 2);
      expectSeededStorage();
    });

    test('photos is unmodifiable', () async {
      await ProgressPhotoStore.load();

      expect(
        () => ProgressPhotoStore.photos.add(_photo(3)),
        throwsUnsupportedError,
      );
    });
  });
}
