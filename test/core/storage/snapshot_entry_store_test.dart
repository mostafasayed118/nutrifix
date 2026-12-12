import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/storage/snapshot_entry_store.dart';

import '../../support/temp_storage.dart';

const String _key = 'snapshotCap';

SnapshotEntryStore<int> _store({int? maxEntries}) {
  return SnapshotEntryStore<int>(
    storageKey: _key,
    storeName: 'SnapshotCapTest',
    idOf: (entry) => entry,
    fromJson: (json) => json['id'] as int,
    toJson: (entry) => <String, dynamic>{'id': entry},
    maxEntries: maxEntries,
  );
}

void main() {
  setUpAll(() async {
    await initIsolatedAppStorage('snapshot_entry_store');
  });

  setUp(() async {
    await AppStorage().erase();
  });

  test('add prunes the oldest entries once past the cap', () async {
    final store = _store(maxEntries: 3);

    for (var id = 1; id <= 5; id++) {
      await store.add(id);
    }

    expect(store.entries, <int>[3, 4, 5]);
    expect(store.nextId, 6);
    final persisted = AppStorage().read<List>(_key);
    expect(
      persisted!.map((item) => (item as Map)['id']).toList(),
      <int>[3, 4, 5],
    );
  });

  test('add does not prune at or below the cap', () async {
    final store = _store(maxEntries: 3);

    await store.add(1);
    await store.add(2);

    expect(store.entries, <int>[1, 2]);

    await store.add(3);

    expect(store.entries, <int>[1, 2, 3]);
  });

  test('load never prunes, even when the stored list is above the cap',
      () async {
    await AppStorage().write(_key, <Object>[
      <String, Object>{'id': 1},
      <String, Object>{'id': 2},
      <String, Object>{'id': 3},
      <String, Object>{'id': 4},
    ]);

    final store = _store(maxEntries: 3);
    await store.load();

    expect(store.entries, <int>[1, 2, 3, 4]);
    expect(AppStorage().read<List>(_key), hasLength(4));
  });

  test('a failed write restores the entries pruned by the add', () async {
    final store = _store(maxEntries: 3);
    for (var id = 1; id <= 3; id++) {
      await store.add(id);
    }

    store.writeOverride = (key, value) async {
      // Mirrors `AppStorage.write`: the container map is filled before the
      // flush can fail.
      AppStorage().writeInMemory(key, value);
      throw StateError('write failed');
    };

    await expectLater(store.add(4), throwsStateError);

    expect(store.entries, <int>[1, 2, 3]);
    expect(store.nextId, 4);
    final persisted = AppStorage().read<List>(_key);
    expect(
      persisted!.map((item) => (item as Map)['id']).toList(),
      <int>[1, 2, 3],
    );
  });

  test('a store without a cap keeps every entry', () async {
    final store = _store();

    for (var id = 1; id <= 20; id++) {
      await store.add(id);
    }

    expect(store.entries, hasLength(20));
  });
}
