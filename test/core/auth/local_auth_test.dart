import 'dart:io';

import 'package:fitness_workout_app_1/core/auth/local_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';

const MethodChannel _pathProviderChannel = MethodChannel(
  'plugins.flutter.io/path_provider',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      _pathProviderChannel,
      (call) async => Directory.systemTemp.path,
    );
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_pathProviderChannel, null);
  });

  setUp(() async {
    await GetStorage.init();
    await GetStorage().erase();
  });

  group('LocalAuth.hashPassword', () {
    test('returns the same hash for the same salt, email, and password', () {
      final first = LocalAuth.hashPassword(
        'a1b2c3d4',
        'user@example.com',
        'Secret123',
      );
      final second = LocalAuth.hashPassword(
        'a1b2c3d4',
        'user@example.com',
        'Secret123',
      );

      expect(first, second);
    });

    test('returns a different hash when the salt changes', () {
      final first = LocalAuth.hashPassword(
        'a1b2c3d4',
        'user@example.com',
        'Secret123',
      );
      final second = LocalAuth.hashPassword(
        'e5f6a7b8',
        'user@example.com',
        'Secret123',
      );

      expect(first, isNot(second));
    });

    test('treats the email as case-insensitive', () {
      final mixedCase = LocalAuth.hashPassword(
        'a1b2c3d4',
        'User@Example.COM',
        'Secret123',
      );
      final trimmedLowercase = LocalAuth.hashPassword(
        'a1b2c3d4',
        '  user@example.com  ',
        'Secret123',
      );

      expect(mixedCase, trimmedLowercase);
    });

    test('returns 64 lowercase hex characters', () {
      final hash = LocalAuth.hashPassword(
        'a1b2c3d4',
        'user@example.com',
        'Secret123',
      );

      expect(hash, matches(RegExp(r'^[0-9a-f]{64}$')));
    });
  });

  group('LocalAuth demo account', () {
    test('is not accepted when no demo defines are present', () {
      const demoEmail = String.fromEnvironment('DEMO_AUTH_EMAIL');
      const demoPassword = String.fromEnvironment('DEMO_AUTH_PASSWORD');
      expect(
        demoEmail.isEmpty && demoPassword.isEmpty,
        isTrue,
        reason: 'flutter test must run without the DEMO_AUTH_* defines',
      );

      expect(LocalAuth.hasDemoAccount, isFalse);
      expect(LocalAuth.validate(demoEmail, demoPassword), isFalse);
      expect(
        LocalAuth.validate('demo-account@example.invalid', 'any-password'),
        isFalse,
      );
    });
  });
}
