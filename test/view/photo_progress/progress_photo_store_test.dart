import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/view/photo_progress/models/progress_photo.dart';
import 'package:nutrifix/view/photo_progress/progress_photo_repository.dart';
import 'package:nutrifix/view/photo_progress/progress_photo_store.dart';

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
    await initIsolatedAppStorage('progress_photo_store');
  });

  setUp(() async {
    ProgressPhotoStore.instance.resetForTest();
    await AppStorage().erase();
  });
  tearDown(ProgressPhotoStore.instance.resetForTest);

  group('ProgressPhotoStore', () {
    test('nextId starts at 1 and advances past the highest id', () async {
      await ProgressPhotoStore.instance.load();
      expect(ProgressPhotoStore.instance.nextId, 1);

      await ProgressPhotoStore.instance
          .add(_photo(ProgressPhotoStore.instance.nextId));
      expect(ProgressPhotoStore.instance.nextId, 2);

      await ProgressPhotoStore.instance.add(_photo(10));
      expect(ProgressPhotoStore.instance.nextId, 11);
    });

    test('a corrupt stored item is skipped without blocking valid entries',
        () async {
      await AppStorage()
          .write(ProgressPhotoRepository.defaultStorageKey, <Object>[
        <String, Object>{'id': 'broken'},
        <String, Object>{
          'id': 2,
          'path': 'progress/2.jpg',
          'date': '2026-01-02',
          'label': '',
        },
      ]);

      await ProgressPhotoStore.instance.load();

      expect(ProgressPhotoStore.instance.photos.map((photo) => photo.id),
          <int>[2]);
      expect(ProgressPhotoStore.instance.nextId, 3);
    });

    test('add and remove keep the in-memory list in sync', () async {
      await ProgressPhotoStore.instance.load();
      await ProgressPhotoStore.instance.add(_photo(1, label: 'Front'));
      await ProgressPhotoStore.instance.add(_photo(2));

      expect(
        ProgressPhotoStore.instance.photos.map((photo) => photo.id),
        <int>[1, 2],
      );
      expect(ProgressPhotoStore.instance.photos.first.label, 'Front');

      await ProgressPhotoStore.instance.remove(1);

      expect(ProgressPhotoStore.instance.photos.single.id, 2);
    });

    test('removing a missing id leaves the list unchanged', () async {
      await ProgressPhotoStore.instance.load();
      await ProgressPhotoStore.instance.add(_photo(1));

      await ProgressPhotoStore.instance.remove(99);

      expect(ProgressPhotoStore.instance.photos.single.id, 1);
    });

    test('a failed write restores the list and nextId and rethrows', () async {
      await ProgressPhotoStore.instance.load();
      await ProgressPhotoStore.instance.add(_photo(1, label: 'Front'));

      ProgressPhotoStore.instance.writeOverride = (key, value) async {
        // Mirrors `AppStorage.write`: the container map is filled before the
        // flush can fail.
        AppStorage().writeInMemory(key, value);
        throw StateError('write failed');
      };

      void expectSeededStorage() {
        final stored =
            AppStorage().read<List>(ProgressPhotoRepository.defaultStorageKey);
        expect(stored, hasLength(1));
        expect((stored!.single as Map)['label'], 'Front');
      }

      await expectLater(
        ProgressPhotoStore.instance.add(_photo(2)),
        throwsStateError,
      );
      expect(ProgressPhotoStore.instance.photos.map((photo) => photo.id),
          <int>[1]);
      expect(ProgressPhotoStore.instance.nextId, 2);
      expectSeededStorage();

      await expectLater(
        ProgressPhotoStore.instance.remove(1),
        throwsStateError,
      );
      expect(ProgressPhotoStore.instance.photos.single.label, 'Front');
      expect(ProgressPhotoStore.instance.nextId, 2);
      expectSeededStorage();
    });

    test('photos is unmodifiable', () async {
      await ProgressPhotoStore.instance.load();

      expect(
        () => ProgressPhotoStore.instance.photos.add(_photo(3)),
        throwsUnsupportedError,
      );
    });
  });
}
