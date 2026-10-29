import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';

const MethodChannel _pathProviderChannel = MethodChannel(
  'plugins.flutter.io/path_provider',
);

/// Points the shared `GetStorage` container at a per-test-file directory.
///
/// The app resolves `GetStorage()` with no container name, so every test file
/// would otherwise open the same `GetStorage.gs` under the system temp
/// directory. Flutter runs test files in parallel isolates, and the file lock
/// then fails with `PathAccessException ... another process has locked`.
///
/// Call this once from `setUpAll`, before any test touches storage: it deletes
/// the previous run's file, so a per-test `erase()` starts from a clean slate.
/// It also stubs `path_provider`, because `GetStorage` asks for the documents
/// directory even when an explicit path is supplied.
///
/// Never remove that stub in `tearDownAll`. `get_storage` resolves the
/// documents directory on **every** queued flush while its `write()`/`remove()`
/// futures return before that flush actually runs, so a flush can still be
/// pending when the last test finishes. Unstubbing turns it into
/// `MissingPluginException` from `getApplicationDocumentsDirectory`, reported as
/// "This test failed after it had already completed". The stub is isolate-local
/// and every test in the file already ran with it installed, so removing it in
/// teardown buys nothing.
Future<void> initIsolatedGetStorage(String name) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    _pathProviderChannel,
    (call) async => Directory.systemTemp.path,
  );

  final dir = Directory(
    '${Directory.systemTemp.path}${Platform.pathSeparator}nutrifix_gs_$name',
  );
  if (dir.existsSync()) {
    dir.deleteSync(recursive: true);
  }
  await GetStorage('GetStorage', dir.path).initStorage;
}
