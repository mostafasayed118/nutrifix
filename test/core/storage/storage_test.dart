import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/storage/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Storage storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    AppStorage.resetForTests();
    storage = AppStorage();
    await storage.ensureReady();
  });

  test('round-trips a bool', () async {
    expect(await storage.setRaw('flag', true), isTrue);
    expect(storage.getRaw('flag'), isTrue);
  });

  test('round-trips a String', () async {
    expect(await storage.setRaw('name', 'nutrifix'), isTrue);
    expect(storage.getRaw('name'), 'nutrifix');
  });

  test('round-trips an int', () async {
    expect(await storage.setRaw('count', 7), isTrue);
    expect(storage.getRaw('count'), 7);
  });

  test('round-trips a double', () async {
    expect(await storage.setRaw('ratio', 5.5), isTrue);
    expect(storage.getRaw('ratio'), 5.5);
  });

  test('round-trips a String list', () async {
    expect(await storage.setRaw('items', <String>['a', 'b']), isTrue);
    expect(storage.getRaw('items'), <String>['a', 'b']);
  });

  test('rejects unsupported value types with a clear error', () async {
    expect(
      () => storage.setRaw('list', <Object>['a']),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('contains and removes raw entries', () async {
    await storage.setRaw('flag', true);

    expect(await storage.containsRaw('flag'), isTrue);
    expect(await storage.removeRaw('flag'), isTrue);
    expect(await storage.containsRaw('flag'), isFalse);
    expect(storage.getRaw('flag'), isNull);
  });
}
