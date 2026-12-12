import 'package:firebase_auth/firebase_auth.dart';

import 'package:nutrifix/core/auth/local_auth.dart';
import 'package:nutrifix/core/utils/app_logger.dart';

/// Single entry point for sign-in, registration, sign-out and password reset.
///
/// Keeps the Firebase/local-auth switch out of the screens and makes the
/// session source consistent across the app.
class AuthenticationRepository {
  /// The local-auth operations default to the real [LocalAuth] statics.
  ///
  /// Tests inject fakes through these parameters so a session-write
  /// failure can be forced without touching storage or Firebase. The
  /// production provider passes nothing, so production always uses the
  /// real implementations and no UI path can reach a fake.
  AuthenticationRepository({
    Future<void> Function(String email, String password)? localRegister,
    Future<void> Function(String email)? localSetSession,
    Future<void> Function(String email)? localDeleteAccount,
  })  : _localRegister = localRegister ?? LocalAuth.register,
        _localSetSession = localSetSession ?? LocalAuth.setSession,
        _localDeleteAccount = localDeleteAccount ?? LocalAuth.deleteAccount;

  final Future<void> Function(String email, String password) _localRegister;
  final Future<void> Function(String email) _localSetSession;
  final Future<void> Function(String email) _localDeleteAccount;

  FirebaseAuth get _auth => FirebaseAuth.instance;

  String? get currentEmail => LocalAuth.currentEmail;

  bool get hasSession => LocalAuth.hasSession;

  /// True only for a signed-in Firebase user whose address is unverified.
  bool get emailNeedsVerification {
    if (LocalAuth.enabled) {
      return false;
    }
    try {
      final user = _auth.currentUser;
      return user != null && !user.emailVerified;
    } catch (error) {
      AppLogger.error(
        'AuthenticationRepository.emailNeedsVerification',
        error,
      );
      return false;
    }
  }

  /// Reloads the Firebase user and reports whether the address is verified
  /// now. Offline mode and a missing user count as verified (nothing to
  /// gate); an unexpected error falls back to the cached flag so a flaky
  /// network never locks out an already-verified user.
  Future<bool> refreshEmailVerification() async {
    if (LocalAuth.enabled) {
      return true;
    }
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return true;
      }
      await user.reload();
      return _auth.currentUser?.emailVerified ?? user.emailVerified;
    } catch (error) {
      AppLogger.error(
        'AuthenticationRepository.refreshEmailVerification',
        error,
      );
      return !emailNeedsVerification;
    }
  }

  Future<void> resendVerificationEmail() async {
    if (LocalAuth.enabled) {
      throw LocalAuthException(
        'Email verification is unavailable in offline mode.',
      );
    }
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No signed-in user.');
    }
    await user.sendEmailVerification();
  }

  Future<void> register({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim();
    if (LocalAuth.enabled) {
      await _localRegister(normalizedEmail, password);
      try {
        await _localSetSession(normalizedEmail);
      } catch (_) {
        // One immediate retry absorbs a transient session-write failure
        // without disturbing the account that was just created.
        try {
          await _localSetSession(normalizedEmail);
        } catch (error) {
          // The account exists but has no session: an orphan. Roll it
          // back so the same email can register again cleanly instead
          // of hitting "could not create account" forever.
          try {
            await _localDeleteAccount(normalizedEmail);
          } catch (cleanupError) {
            AppLogger.error(
              'AuthenticationRepository.register rollback',
              cleanupError,
            );
            // The rollback failed too, so the account really does
            // exist and sign-in is the way forward.
            throw AccountCreatedSignInRequiredException(
              'Your account was created, but it could not be signed in '
              'on this device. Please sign in with your email and '
              'password.',
            );
          }
          rethrow;
        }
      }
      return;
    }
    final credential = await _auth.createUserWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );
    try {
      await credential.user?.sendEmailVerification();
    } catch (error) {
      // Registration still succeeds; the delivery failure is logged.
      AppLogger.error(
        'AuthenticationRepository.sendEmailVerification',
        error,
      );
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim();
    if (LocalAuth.enabled) {
      if (!LocalAuth.validate(normalizedEmail, password)) {
        throw LocalAuthException('Wrong email or password');
      }
      await _localSetSession(normalizedEmail);
      return;
    }
    await _auth.signInWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );
  }

  Future<void> signOut() async {
    if (LocalAuth.enabled) {
      await LocalAuth.clearSession();
      return;
    }
    await _auth.signOut();
    try {
      await LocalAuth.clearSession();
    } catch (error) {
      AppLogger.error('AuthenticationRepository.signOut local session', error);
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    if (LocalAuth.enabled) {
      throw LocalAuthException(
        'Password reset is unavailable in offline mode.',
      );
    }
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  /// Best-effort cleanup used when a profile write fails after the auth
  /// account was created, so registration does not leave a half-created user.
  Future<void> deleteCurrentUser() async {
    if (LocalAuth.enabled) {
      final email = LocalAuth.currentEmail;
      if (email == null) {
        return;
      }
      await _localDeleteAccount(email);
      return;
    }
    try {
      await _auth.currentUser?.delete();
    } catch (error) {
      AppLogger.error('AuthenticationRepository.deleteCurrentUser', error);
      try {
        await _auth.signOut();
      } catch (signOutError) {
        AppLogger.error(
          'AuthenticationRepository.deleteCurrentUser signOut',
          signOutError,
        );
      }
      rethrow;
    }
  }
}

/// The local account was created and the session save failed, and the
/// rollback failed too, so the account really exists: registering again
/// with the same email cannot work, and the way forward is sign-in.
class AccountCreatedSignInRequiredException extends LocalAuthException {
  AccountCreatedSignInRequiredException(super.message);
}
