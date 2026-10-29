import 'package:fitness_workout_app_1/core/utils/sensitive_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.nutrifix.app/backup');

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('harden returns true and calls hardenStorage on iOS', () async {
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return true;
    });

    expect(await SensitiveStorage.harden(), isTrue);
    expect(calls, hasLength(1));
    expect(calls.single.method, 'hardenStorage');
  });

  test('harden returns false when the platform answers null', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => null);

    expect(await SensitiveStorage.harden(), isFalse);
  });

  test('harden returns false instead of rethrowing a channel error', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(code: 'harden_failed');
    });

    expect(await SensitiveStorage.harden(), isFalse);
  });

  test('harden is a no-op away from iOS', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return false;
    });

    expect(await SensitiveStorage.harden(), isTrue);
    expect(calls, isEmpty);
  });
}
