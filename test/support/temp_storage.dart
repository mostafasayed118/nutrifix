import 'dart:io';

import 'package:get_storage/get_storage.dart';

/// Points the shared `GetStorage` container at a per-test-file directory.
///
/// The app resolves `GetStorage()` with no container name, so every test file
/// would otherwise open the same `GetStorage.gs` under the system temp
/// directory. Flutter runs test files in parallel isolates, and the file lock
/// then fails with `PathAccessException ... another process has locked`.
///
/// Call this once from `setUpAll`, before any test touches storage: it deletes
/// the previous run's file, so a per-test `erase()` starts from a clean slate.
Future<void> initIsolatedGetStorage(String name) async {
  final dir = Directory(
    '${Directory.systemTemp.path}${Platform.pathSeparator}nutrifix_gs_$name',
  );
  if (dir.existsSync()) {
    dir.deleteSync(recursive: true);
  }
  await GetStorage('GetStorage', dir.path).initStorage;
}
