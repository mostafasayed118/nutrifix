import 'package:firebase_auth/firebase_auth.dart';

import 'package:nutrifix/core/auth/local_auth.dart';
import 'package:nutrifix/core/utils/app_logger.dart';

/// Single entry point for sign-in, registration, sign-out and password reset.
///
/// Keeps the Firebase/local-auth switch out of the screens and makes the
/// session source consistent across the app.
class AuthenticationRepository {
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
      await LocalAuth.register(normalizedEmail, password);
      await LocalAuth.setSession(normalizedEmail);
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
      await LocalAuth.setSession(normalizedEmail);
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
      await LocalAuth.deleteAccount(email);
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
