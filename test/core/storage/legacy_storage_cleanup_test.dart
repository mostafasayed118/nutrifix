import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/storage/app_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory storageDir;

  setUp(() {
    storageDir = Directory.systemTemp.createTempSync('legacy_storage_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => storageDir.path,
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      null,
    );
    if (storageDir.existsSync()) {
      try {
        storageDir.deleteSync(recursive: true);
      } catch (_) {
        // Windows may still hold the file for a moment.
      }
    }
  });

  File file(String name) =>
      File('${storageDir.path}${Platform.pathSeparator}$name');

  test('deletes the store and its backup', () async {
    file('GetStorage.gs').writeAsStringSync('{"water_2026-12-04": 3}');
    file('GetStorage.gs.bak').writeAsStringSync('{"water_2026-12-03": 2}');

    expect(await AppStorage.removeLegacyStoreFiles(), isTrue);
    expect(file('GetStorage.gs').existsSync(), isFalse);
    expect(file('GetStorage.gs.bak').existsSync(), isFalse);
  });

  test('succeeds when the legacy files are already gone', () async {
    expect(await AppStorage.removeLegacyStoreFiles(), isTrue);
  });

  test('reports a failure when the storage directory cannot be resolved',
      () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => throw PlatformException(code: 'unavailable'),
    );

    expect(await AppStorage.removeLegacyStoreFiles(), isFalse);
  });
}
