// Phase 2 contract: the Drift-backed LocalStore must satisfy the same
// semantics Phase 1 proved on AppStorage. P30: duplicate add and
// missing update fail loudly. P31: a stale operation cannot commit
// after invalidation. P34: a corrupted stored entry is discarded, and
// the store starts from what remains valid.
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/storage/database/app_database.dart';
import 'package:nutrifix/core/storage/drift_local_store.dart';
import 'package:nutrifix/core/storage/local_store.dart';
import 'package:sqlite3/open.dart' as sqlite3_open;

/// A legacy AppStorage-shaped source: store key to JSON entries.
class _FakeLegacySource implements LegacyStoreSource {
  _FakeLegacySource(this.data);

  final Map<String, List<String>> data;

  @override
  Future<List<String>> storeKeys() async => data.keys.toList();

  @override
  Future<List<String>?> readEntries(String storeKey) async => data[storeKey];
}

String _json(Object? value) => jsonEncode(value);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    // drift 2.19.1 pins sqlite3 2.4.5 (newer versions need web ^1.0.0,
    // incompatible with the frozen Firebase constraints), and that
    // version does not bundle a Windows library for VM tests. On a
    // Windows test host, load the OS-provided winsqlite3.dll instead.
    // The app itself uses sqlite3_flutter_libs on mobile; this shim is
    // test-only and Windows-only.
    if (Platform.isWindows) {
      sqlite3_open.open.overrideForAll(
        () => DynamicLibrary.open('winsqlite3.dll'),
      );
    }
  });

  late AppDatabase database;
  late DriftLocalStore store;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    store = DriftLocalStore(database);
  });

  tearDown(() async {
    await store.close();
  });

  test('add and read round-trip entries in key order', () async {
    await store.addEntry('plans', '00000001', _json({'title': 'One'}));
    await store.addEntry('plans', '00000002', _json({'title': 'Two'}));

    expect(await store.readEntries('plans'), <String>[
      _json({'title': 'One'}),
      _json({'title': 'Two'}),
    ]);
  });

  test('duplicate add is rejected and leaves the existing entry unchanged',
      () async {
    await store.addEntry('plans', '00000001', _json({'title': 'One'}));

    await expectLater(
      store.addEntry('plans', '00000001', _json({'title': 'Copy'})),
      throwsStateError,
    );

    expect(await store.readEntries('plans'), <String>[
      _json({'title': 'One'})
    ]);
  });

  test('update of a missing entry fails and creates nothing', () async {
    await expectLater(
      store.updateEntry('plans', '00000009', _json({'title': 'Ghost'})),
      throwsStateError,
    );

    expect(await store.readEntries('plans'), isEmpty);
  });

  test('update of an existing entry replaces it', () async {
    await store.addEntry('plans', '00000001', _json({'title': 'One'}));
    await store.updateEntry('plans', '00000001', _json({'title': 'Uno'}));

    expect(await store.readEntries('plans'), <String>[
      _json({'title': 'Uno'})
    ]);
  });

  test('delete removes an entry; deleting a missing entry fails loudly',
      () async {
    await store.addEntry('plans', '00000001', _json({'title': 'One'}));

    await store.deleteEntry('plans', '00000001');

    expect(await store.readEntries('plans'), isEmpty);
    await expectLater(
      store.deleteEntry('plans', '00000001'),
      throwsStateError,
    );
  });

  test('an operation started before invalidation cannot commit after it',
      () async {
    final pending =
        store.addEntry('plans', '00000001', _json({'title': 'Old'}));
    store.invalidate();

    await expectLater(pending, throwsStateError);
    expect(await store.readEntries('plans'), isEmpty);

    // The store is not bricked: new operations commit on the new generation.
    await store.addEntry('plans', '00000001', _json({'title': 'New'}));
    expect(await store.readEntries('plans'), <String>[
      _json({'title': 'New'})
    ]);
  });

  test('watch emits the current entries and later changes', () async {
    await store.addEntry('plans', '00000001', _json({'title': 'One'}));

    final expectation = expectLater(
      store.watchEntries('plans'),
      emitsThrough(<String>[
        _json({'title': 'One'}),
        _json({'title': 'Two'})
      ]),
    );
    await store.addEntry('plans', '00000002', _json({'title': 'Two'}));
    await expectation;
  });

  test('clear removes every entry of a store only', () async {
    await store.addEntry('plans', '00000001', _json({'title': 'One'}));
    await store.addEntry('water', '00000001', _json({'ml': 250}));

    await store.clearStore('plans');

    expect(await store.readEntries('plans'), isEmpty);
    expect(await store.readEntries('water'), hasLength(1));
  });

  test('a corrupted stored entry is discarded on read', () async {
    await store.addEntry('plans', '00000001', _json({'title': 'One'}));
    await database.into(database.userEntries).insert(
          UserEntriesCompanion.insert(
            storeKey: 'plans',
            entryKey: '00000002',
            dataJson: 'not-json{{',
            updatedAt: DateTime.now(),
          ),
        );

    expect(await store.readEntries('plans'), <String>[
      _json({'title': 'One'})
    ]);
  });

  test('migration copies legacy entries once and never duplicates', () async {
    final legacy = _FakeLegacySource(<String, List<String>>{
      'mealPlans': <String>[
        _json({'title': 'One', 'description': 'D1'}),
        _json({'title': 'Two', 'description': 'D2'}),
      ],
      'manualHealthEntries': <String>[
        _json({
          '2026-12-10': {'steps': 10}
        })
      ],
    });

    expect(await store.migrateLegacy(legacy), isTrue);

    expect(await store.readEntries('mealPlans'), <String>[
      _json({'title': 'One', 'description': 'D1'}),
      _json({'title': 'Two', 'description': 'D2'}),
    ]);
    expect(
      await store.readEntries('manualHealthEntries'),
      <String>[
        _json({
          '2026-12-10': {'steps': 10}
        })
      ],
    );

    // Second run is a no-op: entries are not duplicated.
    expect(await store.migrateLegacy(legacy), isFalse);
    expect(await store.readEntries('mealPlans'), hasLength(2));
  });

  test('cached exercise and food tables round-trip API payloads', () async {
    await database.into(database.cachedExercises).insert(
          CachedExercisesCompanion.insert(
            externalId: 42,
            name: 'Squat',
            dataJson: _json({'id': 42, 'name': 'Squat'}),
            fetchedAt: DateTime(2026, 12, 10),
          ),
        );
    await database.into(database.cachedFoods).insert(
          CachedFoodsCompanion.insert(
            source: 'off',
            externalId: const Value('3017620422003'),
            name: 'Nutella',
            dataJson:
                _json({'code': '3017620422003', 'product_name': 'Nutella'}),
            fetchedAt: DateTime(2026, 12, 10),
          ),
        );

    final exercises = await database.select(database.cachedExercises).get();
    final foods = await database.select(database.cachedFoods).get();

    expect(exercises.single.name, 'Squat');
    expect(jsonDecode(exercises.single.dataJson)['id'], 42);
    expect(foods.single.source, 'off');
    expect(foods.single.externalId, '3017620422003');
  });
}
