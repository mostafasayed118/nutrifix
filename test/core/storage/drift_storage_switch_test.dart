// Part A read-switch proof: the migrated stores must run on Drift
// through the LocalStore contract. Writes through the facades land in
// Drift (and only Drift), the one-time AppStorage migration feeds
// Drift, and after that a disagreeing AppStorage value is ignored.
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/ai/saved_plan_store.dart';
import 'package:nutrifix/core/settings/local_profile.dart';
import 'package:nutrifix/core/settings/manual_health_store.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/storage/database/app_database.dart';
import 'package:nutrifix/core/storage/drift_local_store.dart';
import 'package:nutrifix/core/storage/drift_storage.dart';
import 'package:nutrifix/core/storage/local_store.dart';
import 'package:nutrifix/core/storage/storage.dart';
import 'package:sqlite3/open.dart' as sqlite3_open;

import '../../support/temp_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    // Same Windows VM shim as drift_local_store_test.dart (Phase 2):
    // sqlite3 2.4.5 bundles no Windows library for VM tests, so the OS
    // winsqlite3.dll is loaded instead. Test-only, no copied binaries.
    if (Platform.isWindows) {
      sqlite3_open.open.overrideForAll(
        () => DynamicLibrary.open('winsqlite3.dll'),
      );
    }
  });

  late AppDatabase database;
  late DriftLocalStore store;
  late DriftStorage driftStorage;

  setUp(() async {
    await initIsolatedAppStorage('drift_storage_switch');
    database = AppDatabase(NativeDatabase.memory());
    store = DriftLocalStore(database);
    driftStorage = DriftStorage(localStore: store, legacy: AppStorage());
    DriftStorage.installForTesting(driftStorage);
  });

  tearDown(() async {
    DriftStorage.resetForTests();
    await store.close();
  });

  test('LocalProfile writes go to Drift and read back from there', () async {
    await driftStorage.ensureReady();
    await LocalProfile.save(<String, dynamic>{'name': 'Drift Name'});

    expect(LocalProfile.read()['name'], 'Drift Name');
    final entries = await store.readEntries('localProfile');
    expect(entries, hasLength(1));
    expect(
      (jsonDecode(entries.single) as Map<String, dynamic>)['name'],
      'Drift Name',
    );
    // The legacy store was not written.
    expect(AppStorage().read('localProfile'), isNull);
  });

  test('migration seeds Drift once and Drift wins over AppStorage', () async {
    // Seed the legacy shapes exactly as the old facades stored them.
    await AppStorage().write('localProfile', <String, dynamic>{
      'name': 'Legacy Name',
    });
    await AppStorage().write('mealPlans', <Object>[
      <String, dynamic>{'title': 'Legacy Plan', 'description': 'D1'},
    ]);
    await AppStorage().write('water_2026-12-10', 5);

    expect(
      await store.migrateLegacy(
        AppStorageLegacySource(storage: AppStorage()),
      ),
      isTrue,
    );
    await driftStorage.ensureReady();

    expect(LocalProfile.read()['name'], 'Legacy Name');
    final plans = SavedPlanStore(storageKey: 'mealPlans').read();
    expect(plans, hasLength(1));
    expect(plans.single['title'], 'Legacy Plan');
    expect(driftStorage.read<int>('water_2026-12-10'), 5);

    // A disagreeing AppStorage value after migration is ignored.
    await AppStorage().write('localProfile', <String, dynamic>{
      'name': 'AppStorage Value',
    });
    expect(LocalProfile.read()['name'], 'Legacy Name');
  });

  test('SavedPlanStore save persists to Drift only', () async {
    await driftStorage.ensureReady();
    final plans = SavedPlanStore(storageKey: 'mealPlans');
    await plans.save(title: 'Drift Plan', description: 'Saved on Drift');

    expect(plans.read().single['title'], 'Drift Plan');
    final entries = await store.readEntries('mealPlans');
    expect(entries, hasLength(1));
    expect(
      (jsonDecode(entries.single) as Map<String, dynamic>)['title'],
      'Drift Plan',
    );
    expect(AppStorage().read('mealPlans'), isNull);
  });

  test('ManualHealthStore round-trips through Drift', () async {
    await driftStorage.ensureReady();
    final health = ManualHealthStore();
    final date = DateTime(2026, 12, 10);
    await health.saveSteps(1234, date);

    expect(health.stepsFor(date), 1234);
    final entries = await store.readEntries('manualHealthEntries');
    expect(entries, hasLength(1));
    final decoded = jsonDecode(entries.single) as Map<String, dynamic>;
    expect(decoded['2026-12-10'], containsPair('steps', 1234));
    expect(AppStorage().read('manualHealthEntries'), isNull);
  });

  test('medicines raw entries round-trip through Drift', () async {
    await driftStorage.ensureReady();
    final Storage storage = driftStorage;

    expect(
      await storage.setRaw('medicines', <String>['{"medicineName":"A"}']),
      isTrue,
    );
    expect(
      storage.getRaw('medicines'),
      <String>['{"medicineName":"A"}'],
    );
    expect(
      await store.readEntries('medicines'),
      <String>['{"medicineName":"A"}'],
    );
    expect(AppStorage().getRaw('medicines'), isNull);
  });

  test('a non-migrated key still delegates to the legacy store', () async {
    await driftStorage.ensureReady();
    await driftStorage.write('darkMode', true);

    expect(driftStorage.read<bool>('darkMode'), isTrue);
    expect(AppStorage().read<bool>('darkMode'), isTrue);
    expect(await store.readEntries('darkMode'), isEmpty);
  });
}
