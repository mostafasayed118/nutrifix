import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/storage/snapshot_entry_store.dart';

import '../../support/temp_storage.dart';

const String _key = 'snapshotGen';

SnapshotEntryStore<int> _store() {
  return SnapshotEntryStore<int>(
    storageKey: _key,
    storeName: 'SnapshotGenTest',
    idOf: (entry) => entry,
    fromJson: (json) => json['id'] as int,
    toJson: (entry) => <String, dynamic>{'id': entry},
  );
}

void main() {
  setUpAll(() async {
    await initIsolatedAppStorage('snapshot_generation');
  });

  setUp(() async {
    await AppStorage().erase();
  });

  test('a mutation started before clear does not commit after the clear',
      () async {
    final store = _store();

    final pending = store.add(9);
    store.clear();
    await pending;

    expect(store.entries, isEmpty);
    expect(AppStorage().read<List>(_key), isNull);
  });

  test('a failed persist after clear does not resurrect the rolled-back rows',
      () async {
    final store = _store();
    await store.add(1);

    store.writeOverride = (key, value) async {
      store.clear();
      throw StateError('write failed');
    };

    await expectLater(store.add(2), throwsStateError);

    expect(store.entries, isEmpty);
  });
}
