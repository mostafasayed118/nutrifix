import 'package:fitness_workout_app_1/core/cache/cache_helper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CacheHelper helper;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    helper = CacheHelper();
    await helper.init();
  });

  test('round-trips a bool', () async {
    expect(await helper.saveData(key: 'flag', value: true), isTrue);
    expect(helper.getData(key: 'flag'), isTrue);
    expect(await helper.containsKey(key: 'flag'), isTrue);
  });

  test('round-trips a String', () async {
    expect(await helper.saveData(key: 'name', value: 'nutrifix'), isTrue);
    expect(helper.getData(key: 'name'), 'nutrifix');
    expect(helper.getDataString(key: 'name'), 'nutrifix');
  });

  test('getDataString returns null for a non-String value', () async {
    await helper.saveData(key: 'count', value: 7);
    expect(helper.getDataString(key: 'count'), isNull);
  });

  test('round-trips an int', () async {
    expect(await helper.saveData(key: 'count', value: 7), isTrue);
    expect(helper.getData(key: 'count'), 7);
  });

  test('round-trips a double', () async {
    expect(await helper.saveData(key: 'ratio', value: 5.5), isTrue);
    expect(helper.getData(key: 'ratio'), 5.5);
  });

  test('removes data', () async {
    await helper.saveData(key: 'name', value: 'nutrifix');
    expect(await helper.removeData(key: 'name'), isTrue);
    expect(helper.getData(key: 'name'), isNull);
    expect(await helper.containsKey(key: 'name'), isFalse);
  });

  test('reports containsKey before and after saving', () async {
    expect(await helper.containsKey(key: 'token'), isFalse);
    await helper.saveData(key: 'token', value: 'abc');
    expect(await helper.containsKey(key: 'token'), isTrue);
  });

  test('clears all keys', () async {
    await helper.saveData(key: 'a', value: 'one');
    await helper.saveData(key: 'b', value: 2);
    await helper.saveData(key: 'c', value: false);

    expect(await helper.clearData(), isTrue);
    expect(helper.getData(key: 'a'), isNull);
    expect(helper.getData(key: 'b'), isNull);
    expect(helper.getData(key: 'c'), isNull);
    expect(await helper.containsKey(key: 'a'), isFalse);
  });

  test('put stores String, bool, int and double values', () async {
    await helper.put(key: 'text', value: 'hello');
    await helper.put(key: 'flag', value: true);
    await helper.put(key: 'number', value: 42);
    await helper.put(key: 'ratio', value: 2.5);

    expect(helper.getData(key: 'text'), 'hello');
    expect(helper.getData(key: 'flag'), isTrue);
    expect(helper.getData(key: 'number'), 42);
    expect(helper.getData(key: 'ratio'), 2.5);
  });

  test('rejects unsupported value types with a clear error', () async {
    expect(
      () => helper.saveData(key: 'list', value: <String>['a']),
      throwsA(isA<ArgumentError>()),
    );
    expect(
      () => helper.put(key: 'list', value: <String>['a']),
      throwsA(isA<ArgumentError>()),
    );
  });
}
