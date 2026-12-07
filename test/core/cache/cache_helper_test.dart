import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/cache/cache_helper.dart';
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
  });

  test('round-trips a String', () async {
    expect(await helper.saveData(key: 'name', value: 'nutrifix'), isTrue);
    expect(helper.getData(key: 'name'), 'nutrifix');
  });

  test('round-trips an int', () async {
    expect(await helper.saveData(key: 'count', value: 7), isTrue);
    expect(helper.getData(key: 'count'), 7);
  });

  test('round-trips a double', () async {
    expect(await helper.saveData(key: 'ratio', value: 5.5), isTrue);
    expect(helper.getData(key: 'ratio'), 5.5);
  });

  test('rejects unsupported value types with a clear error', () async {
    expect(
      () => helper.saveData(key: 'list', value: <String>['a']),
      throwsA(isA<ArgumentError>()),
    );
  });
}
