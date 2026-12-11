import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/storage/drift_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  // The read-switch storage opens its Drift database through
  // path_provider. Without a handler the platform channel never
  // answers inside FakeAsync widget tests, so the first migrated
  // write would stall the whole submit chain. Answer with a real
  // temp directory instead: the database open then fails fast in the
  // VM (no bundled sqlite library) and DriftStorage falls back to
  // the legacy store, exactly like the pre-switch tests expect.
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
  await AppStorage.init();
}
