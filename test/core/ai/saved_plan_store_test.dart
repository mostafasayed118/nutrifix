import 'package:fitness_workout_app_1/core/ai/saved_plan_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';

import '../../support/temp_storage.dart';

const _key = 'savedPlans';

SavedPlanStore _failingStore() => SavedPlanStore(
      storageKey: _key,
      // Mirrors `GetStorage.write`: the container map is filled before the
      // flush can fail, so the bad payload is readable unless the store
      // restores the previous one.
      write: (key, value) async {
        GetStorage().writeInMemory(key, value);
        throw Exception('disk full');
      },
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedGetStorage('saved_plan_store');
  });

  setUp(() async {
    await GetStorage().erase();
  });

  test('save persists only the title and the description', () async {
    final store = SavedPlanStore(storageKey: _key);

    await store.save(title: 'One', description: 'D1');

    expect(GetStorage().read<List>(_key), <Object>[
      {'title': 'One', 'description': 'D1'},
    ]);
    expect(store.read(), <Object>[
      {'title': 'One', 'description': 'D1'},
    ]);
  });

  test('a legacy stored subtitle is never returned', () async {
    GetStorage().writeInMemory(_key, <Object>[
      {'title': 'One', 'subtitle': 'Stale', 'description': 'D1'},
    ]);

    final entry = SavedPlanStore(storageKey: _key).read().single;

    expect(entry.keys, unorderedEquals(<String>['title', 'description']));
    expect(entry['title'], 'One');
  });

  test('contains matches an existing plan only', () async {
    final store = SavedPlanStore(storageKey: _key);
    await store.save(title: 'One', description: 'D1');

    expect(store.contains(title: 'One', description: 'D1'), isTrue);
    expect(store.contains(title: 'One', description: 'D2'), isFalse);
    expect(store.contains(title: 'Two', description: 'D1'), isFalse);
  });

  test('a failed save leaves the stored plans untouched and rethrows',
      () async {
    await SavedPlanStore(storageKey: _key)
        .save(title: 'Keep', description: 'D1');

    await expectLater(
      _failingStore().save(title: 'Lost', description: 'D2'),
      throwsA(isA<Exception>()),
    );

    expect(GetStorage().read<List>(_key), hasLength(1));
    expect(SavedPlanStore(storageKey: _key).read().single['title'], 'Keep');
  });

  test('a failed delete restores the removed entry and rethrows', () async {
    await SavedPlanStore(storageKey: _key)
        .save(title: 'Keep', description: 'D1');

    await expectLater(
      _failingStore().deleteAt(0),
      throwsA(isA<Exception>()),
    );

    expect(GetStorage().read<List>(_key), hasLength(1));
    expect(SavedPlanStore(storageKey: _key).read().single['title'], 'Keep');
  });

  test('deleteAt removes the entry at that index', () async {
    final store = SavedPlanStore(storageKey: _key);
    await store.save(title: 'One', description: 'D1');
    await store.save(title: 'Two', description: 'D2');

    await store.deleteAt(0);

    expect(store.read(), <Object>[
      {'title': 'Two', 'description': 'D2'},
    ]);
  });

  test('read accepts an untyped legacy map', () {
    GetStorage().writeInMemory(_key, <Object>[
      <Object?, Object?>{'title': 'One', 'description': 'D1'},
    ]);

    expect(SavedPlanStore(storageKey: _key).read(), <Object>[
      {'title': 'One', 'description': 'D1'},
    ]);
  });

  test('read skips every malformed entry', () async {
    GetStorage().writeInMemory(_key, <Object>[
      {'title': 'One', 'description': 'D1'},
      {'title': 'Two'},
      {'title': '   ', 'description': 'D3'},
      'not a map',
    ]);

    expect(SavedPlanStore(storageKey: _key).read(), <Object>[
      {'title': 'One', 'description': 'D1'},
    ]);
  });

  test('read survives a corrupt storage container', () {
    GetStorage().writeInMemory(_key, 'not-a-list');

    expect(SavedPlanStore(storageKey: _key).read(), isEmpty);
  });
}
