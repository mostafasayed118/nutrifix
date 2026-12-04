import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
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
  await AppStorage.init();
}
