import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/storage/drift_storage.dart';
import 'package:nutrifix/core/storage/local_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A [LocalStore] that always refuses to open, so [DriftStorage] takes
/// its documented degraded path and every migrated key is served by the
/// legacy [AppStorage] instead.
///
/// The harness used to rely on the environment for this: the sqlite3
/// package finds no `sqlite3.dll` in a Windows VM test, so the open
/// failed fast and the fallback engaged. On Linux the same package
/// loads the system `libsqlite3.so` when one is installed (GitHub
/// runners ship the development symlink), the open succeeded against a
/// real file in a fixed temp directory shared by every test file, and
/// the suites these tests were written against silently changed
/// meaning: stale entries leaked across tests, reads served a cache
/// that `AppStorage.erase()` never clears, and real file IO awaited
/// inside FakeAsync widget tests never completed. Tests that exercise
/// Drift itself install an in-memory database explicitly afterwards
/// (see drift_storage_switch_test.dart), so forcing the fallback here
/// keeps every other suite on the legacy path on every platform.
class _UnavailableLocalStore implements LocalStore {
  Never _refuse() =>
      throw StateError('SQLite is unavailable in this test harness.');

  @override
  int get generation => 0;

  @override
  void invalidate() {}

  @override
  Future<List<String>> readEntries(String storeKey) async => _refuse();

  @override
  Future<List<String>> storeKeys() async => _refuse();

  @override
  Future<void> addEntry(
          String storeKey, String entryKey, String jsonEntry) async =>
      _refuse();

  @override
  Future<void> updateEntry(
          String storeKey, String entryKey, String jsonEntry) async =>
      _refuse();

  @override
  Future<void> deleteEntry(String storeKey, String entryKey) async => _refuse();

  @override
  Stream<List<String>> watchEntries(String storeKey) =>
      throw StateError('SQLite is unavailable in this test harness.');

  @override
  Future<void> clearStore(String storeKey) async => _refuse();

  @override
  Future<bool> migrateLegacy(LegacyStoreSource source) async => _refuse();

  @override
  Future<void> close() async {}
}

/// Resets the shared [AppStorage] so a test file starts from an empty store.
///
/// [AppStorage] sits on `SharedPreferences`, so the mock replaces the platform
/// store with an in-memory map: tests never touch the real device file and
/// parallel test files cannot lock each other out.
///
/// [name] is kept for call-site readability; the mock store is isolate-local,
/// so the isolation comes from the test runner rather than the name.
Future<void> initIsolatedAppStorage(String name) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues(<String, Object>{});
  AppStorage.resetForTests();
  // The Drift-backed singleton must not leak a previous file's cache
  // (or an installed test database) into this one.
  DriftStorage.resetForTests();
  // Force the documented degraded path deterministically (see
  // _UnavailableLocalStore): the suites using this harness were
  // written against the legacy store, and whether the native sqlite
  // library loads must not change what they run against. The
  // read-switch storage still opens its database through
  // path_provider, so the handler below stays for any suite that
  // installs a real Drift database afterwards.
  // Tests that exercise Drift itself install an in-memory database
  // explicitly (see drift_storage_switch_test.dart).
  final docsDir = Directory(
    '${Directory.systemTemp.path}${Platform.pathSeparator}'
    'nutrifix_flutter_test_docs',
  );
  await docsDir.create(recursive: true);
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (call) async => docsDir.path,
  );
  DriftStorage.installForTesting(
    DriftStorage(localStore: _UnavailableLocalStore(), legacy: AppStorage()),
  );
  await AppStorage.init();
}
