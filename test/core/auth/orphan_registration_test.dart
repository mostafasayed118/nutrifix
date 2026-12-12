// P29: if saving the local session fails after the local account was
// created, registration must not leave an orphan account behind.
//
// The repository takes its local-auth operations through constructor
// parameters (defaulting to the real LocalAuth statics), so these tests
// inject an in-memory fake whose session write can be forced to fail.
// No real account is created and Firebase is never touched: the local
// branch is selected by flipping LocalAuth.enabled, exactly like the
// existing local-auth tests do.
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/auth/local_auth.dart';
import 'package:nutrifix/core/data/repositories/authentication_repository.dart';

class _FakeLocalAuth {
  final Map<String, String> accounts = <String, String>{};
  final Set<String> sessions = <String>{};

  int setSessionCalls = 0;
  int deleteAccountCalls = 0;

  /// How many of the next session writes should fail. A huge number
  /// means "always fails" for the duration of a test.
  int failSetSessionTimes = 0;

  bool failDeleteAccount = false;

  String _key(String email) => email.trim().toLowerCase();

  Future<void> register(String email, String password) async {
    final key = _key(email);
    if (accounts.containsKey(key)) {
      throw LocalAuthException('Could not create account with these details.');
    }
    accounts[key] = password;
  }

  Future<void> setSession(String email) async {
    setSessionCalls++;
    if (setSessionCalls <= failSetSessionTimes) {
      throw LocalAuthException('Could not save the session on this device.');
    }
    sessions.add(_key(email));
  }

  Future<void> deleteAccount(String email) async {
    deleteAccountCalls++;
    if (failDeleteAccount) {
      throw LocalAuthException('Could not remove the account on this device.');
    }
    final key = _key(email);
    accounts.remove(key);
    sessions.remove(key);
  }

  AuthenticationRepository repository() {
    return AuthenticationRepository(
      localRegister: register,
      localSetSession: setSession,
      localDeleteAccount: deleteAccount,
    );
  }
}

void main() {
  late bool initialLocalAuthEnabled;

  setUp(() {
    initialLocalAuthEnabled = LocalAuth.enabled;
    LocalAuth.enabled = true;
  });

  tearDown(() {
    LocalAuth.enabled = initialLocalAuthEnabled;
  });

  const email = 'orphan@example.com';
  const password = 'Secret123';

  test('a clean registration saves the session and never rolls back', () async {
    final fake = _FakeLocalAuth();
    final repository = fake.repository();

    await repository.register(email: email, password: password);

    expect(fake.accounts.keys, contains(email));
    expect(fake.sessions, contains(email));
    expect(fake.deleteAccountCalls, 0);
  });

  test(
    'a session save that fails once succeeds on the immediate retry and '
    'keeps the account',
    () async {
      final fake = _FakeLocalAuth()..failSetSessionTimes = 1;
      final repository = fake.repository();

      await repository.register(email: email, password: password);

      expect(fake.setSessionCalls, 2);
      expect(fake.deleteAccountCalls, 0);
      expect(fake.accounts.keys, contains(email));
      expect(fake.sessions, contains(email));
    },
  );

  test(
    'a session save that keeps failing rolls the just-created account '
    'back, so the same email can register again cleanly',
    () async {
      final fake = _FakeLocalAuth()..failSetSessionTimes = 999;
      final repository = fake.repository();

      await expectLater(
        repository.register(email: email, password: password),
        throwsA(isA<LocalAuthException>()),
      );

      // No orphan: the account created a moment ago was removed again.
      expect(fake.deleteAccountCalls, 1);
      expect(fake.accounts, isEmpty);
      expect(fake.sessions, isEmpty);

      // And the user is not stuck: retrying with the same email works
      // as soon as the session write stops failing.
      fake.failSetSessionTimes = fake.setSessionCalls;
      await repository.register(email: email, password: password);
      expect(fake.accounts.keys, contains(email));
      expect(fake.sessions, contains(email));
    },
  );

  test(
    'when the rollback itself fails, the error tells the user the '
    'account exists and to sign in with it',
    () async {
      final fake = _FakeLocalAuth()
        ..failSetSessionTimes = 999
        ..failDeleteAccount = true;
      final repository = fake.repository();

      await expectLater(
        repository.register(email: email, password: password),
        throwsA(
          isA<AccountCreatedSignInRequiredException>().having(
            (error) => error.message,
            'message',
            contains('sign in'),
          ),
        ),
      );

      expect(fake.deleteAccountCalls, 1);
      // The double failure leaves the account in place, which is why
      // the message must point at sign-in instead of a retry.
      expect(fake.accounts.keys, contains(email));
      expect(fake.sessions, isEmpty);
    },
  );
}
