import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/auth/local_auth.dart';
import 'package:nutrifix/core/storage/app_storage.dart';

import '../../support/temp_storage.dart';

const MethodChannel _pathProviderChannel = MethodChannel(
  'plugins.flutter.io/path_provider',
);

String _legacyHash(String salt, String email, String password) {
  return sha256
      .convert(utf8.encode('$salt:${email.trim().toLowerCase()}:$password'))
      .toString();
}

Map<String, dynamic> _storedEntry(String email) {
  final all = AppStorage().read('localAuthUsers') as Map;
  return Map<String, dynamic>.from(all[email.trim().toLowerCase()] as Map);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      _pathProviderChannel,
      (call) async => Directory.systemTemp.path,
    );
    await initIsolatedAppStorage('local_auth');
  });

  setUp(() async {
    await AppStorage().erase();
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

  group('LocalAuth.deriveKey (PBKDF2-HMAC-SHA256)', () {
    test('matches the published vectors', () {
      expect(
        LocalAuth.deriveKey('password', 'salt', 1),
        '120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b',
      );
      expect(
        LocalAuth.deriveKey('password', 'salt', 2),
        'ae4d0c95af6b46d32d0adff928f06dd02a303f8ef3c251dfd6e2d85a95474c43',
      );
      expect(
        LocalAuth.deriveKey('password', 'salt', 4096),
        'c5e478d59288c841aa530db6845c4c8d962893a001ce4e11a4963873aa98134a',
      );
    });
  });

  group('LocalAuth.register and validate', () {
    test('stores a PBKDF2 entry that validate accepts', () async {
      const email = 'new-user@example.com';

      await LocalAuth.register(email, 'Secret123');

      final stored = _storedEntry(email);
      expect(stored['kdf'], LocalAuth.kdfId);
      expect(stored['iterations'], LocalAuth.kdfIterations);
      expect(stored['hash'], isNot(contains('Secret123')));
      expect(LocalAuth.validate(email, 'Secret123'), isTrue);
      expect(LocalAuth.validate(email, 'wrong-password'), isFalse);
    });

    test('refuses to register the same email twice', () async {
      await LocalAuth.register('dup@example.com', 'Secret123');

      await expectLater(
        LocalAuth.register('dup@example.com', 'Other123'),
        throwsA(isA<LocalAuthException>()),
      );
    });

    test('rejects a legacy single-round hash instead of upgrading it', () {
      const email = 'legacy@example.com';
      const salt = 'a1b2c3d4e5f6';
      const password = 'Secret123';
      final legacy = _legacyHash(salt, email, password);
      AppStorage().write('localAuthUsers', {
        email: {'salt': salt, 'hash': legacy},
      });

      expect(LocalAuth.validate(email, password), isFalse);
      expect(_storedEntry(email).containsKey('kdf'), isFalse);
      expect(_storedEntry(email)['hash'], legacy);
    });

    test('rejects a current-format hash stored without the kdf marker', () {
      const email = 'no-marker@example.com';
      const salt = 'a1b2c3d4e5f6';
      const password = 'Secret123';
      final hash = LocalAuth.hashPassword(salt, email, password);
      AppStorage().write('localAuthUsers', {
        email: {
          'salt': salt,
          'hash': hash,
          'iterations': LocalAuth.kdfIterations,
        },
      });

      expect(LocalAuth.validate(email, password), isFalse);
    });

    test('rejects a stored iteration count that differs from the constant', () {
      const email = 'old-rounds@example.com';
      const salt = 'a1b2c3d4e5f6';
      const password = 'Secret123';
      final hash = LocalAuth.deriveKey(password, '$salt:$email', 4096);
      AppStorage().write('localAuthUsers', {
        email: {
          'salt': salt,
          'hash': hash,
          'kdf': LocalAuth.kdfId,
          'iterations': 4096,
        },
      });

      expect(LocalAuth.validate(email, password), isFalse);
    });

    test('reports a corrupt account store instead of treating it as empty', () {
      AppStorage().write('localAuthUsers', 'corrupt');

      expect(
        () => LocalAuth.validate('user@example.com', 'Secret123'),
        throwsA(isA<LocalAuthException>()),
      );
    });

    test('rejects a legacy entry for any password without upgrading it', () {
      const email = 'legacy-wrong@example.com';
      const salt = '0f0e0d0c0b0a';
      final legacy = _legacyHash(salt, email, 'Secret123');
      AppStorage().write('localAuthUsers', {
        email: {'salt': salt, 'hash': legacy},
      });

      expect(LocalAuth.validate(email, 'Secret123'), isFalse);
      expect(LocalAuth.validate(email, 'not-it'), isFalse);
      expect(_storedEntry(email)['hash'], legacy);
      expect(_storedEntry(email).containsKey('kdf'), isFalse);
    });
  });

  group('LocalAuth session source', () {
    test('signs in through Firebase Authentication by default', () {
      expect(LocalAuth.enabled, isFalse);
    });

    test('reports signed out when no Firebase app is available', () {
      expect(LocalAuth.currentEmail, isNull);
      expect(LocalAuth.hasSession, isFalse);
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

  group('LocalAuth.deleteAccount', () {
    late bool initialLocalAuthEnabled;

    setUp(() {
      initialLocalAuthEnabled = LocalAuth.enabled;
      LocalAuth.enabled = true;
    });

    tearDown(() {
      LocalAuth.enabled = initialLocalAuthEnabled;
    });

    test('removes the account and clears a matching session', () async {
      const email = 'rollback@example.com';
      await LocalAuth.register(email, 'Secret123');
      await LocalAuth.setSession(email);
      expect(LocalAuth.hasSession, isTrue);

      await LocalAuth.deleteAccount(' Rollback@Example.com ');

      expect(LocalAuth.hasSession, isFalse);
      expect(LocalAuth.currentEmail, isNull);
      expect(LocalAuth.validate(email, 'Secret123'), isFalse);

      // The entry is really gone, so the address can be registered again.
      await LocalAuth.register(email, 'Secret123');
      expect(LocalAuth.validate(email, 'Secret123'), isTrue);
    });

    test('leaves another account and its session alone', () async {
      await LocalAuth.register('kept@example.com', 'Secret123');
      await LocalAuth.register('removed@example.com', 'Secret123');
      await LocalAuth.setSession('kept@example.com');

      await LocalAuth.deleteAccount('removed@example.com');

      expect(LocalAuth.currentEmail, 'kept@example.com');
      expect(LocalAuth.hasSession, isTrue);
      expect(LocalAuth.validate('kept@example.com', 'Secret123'), isTrue);
      expect(LocalAuth.validate('removed@example.com', 'Secret123'), isFalse);
    });
  });
}
