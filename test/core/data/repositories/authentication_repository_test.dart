import 'package:fitness_workout_app_1/core/auth/local_auth.dart';
import 'package:fitness_workout_app_1/core/data/repositories/authentication_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';

import '../../../support/temp_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AuthenticationRepository repository;

  setUpAll(() async {
    await initIsolatedGetStorage('authentication_repository');
  });

  setUp(() async {
    await GetStorage().erase();
    LocalAuth.enabled = true;
    repository = AuthenticationRepository();
  });

  tearDown(() async {
    LocalAuth.enabled = false;
    await GetStorage().erase();
  });

  test('register stores a local user and starts a session', () async {
    await repository.register(
      email: 'local-user@example.com',
      password: 'Secret123',
    );

    expect(repository.currentEmail, 'local-user@example.com');
    expect(repository.hasSession, isTrue);
    expect(LocalAuth.validate('local-user@example.com', 'Secret123'), isTrue);
  });

  test('signIn rejects a wrong password', () async {
    await repository.register(
      email: 'local-user@example.com',
      password: 'Secret123',
    );
    await repository.signOut();

    await expectLater(
      repository.signIn(
        email: 'local-user@example.com',
        password: 'wrong-password',
      ),
      throwsA(isA<LocalAuthException>()),
    );
  });

  test('signIn and signOut manage the local session', () async {
    await repository.register(
      email: 'local-user@example.com',
      password: 'Secret123',
    );
    await repository.signOut();
    expect(repository.hasSession, isFalse);

    await repository.signIn(
      email: '  local-user@example.com  ',
      password: 'Secret123',
    );
    expect(repository.currentEmail, 'local-user@example.com');
    expect(repository.hasSession, isTrue);

    await repository.signOut();
    expect(repository.hasSession, isFalse);
  });

  test('password reset is unavailable and deletion removes the local account',
      () async {
    await expectLater(
      repository.sendPasswordResetEmail('local-user@example.com'),
      throwsA(isA<LocalAuthException>()),
    );
    await repository.register(
      email: 'local-user@example.com',
      password: 'Secret123',
    );
    expect(repository.hasSession, isTrue);

    await repository.deleteCurrentUser();

    expect(repository.hasSession, isFalse);
    // The account itself is gone, so the address can register again.
    await expectLater(
      repository.register(
        email: 'local-user@example.com',
        password: 'Secret123',
      ),
      completes,
    );
  });

  test('local mode cannot request email verification', () async {
    expect(repository.emailNeedsVerification, isFalse);
    await expectLater(
      repository.resendVerificationEmail(),
      throwsA(isA<LocalAuthException>()),
    );
  });
}
