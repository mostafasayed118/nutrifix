import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../auth/local_auth.dart';

/// Single entry point for sign-in, registration, sign-out and password reset.
///
/// Keeps the Firebase/local-auth switch out of the screens and makes the
/// session source consistent across the app.
class AuthenticationRepository extends GetxController {
  static AuthenticationRepository get instance => Get.find();

  FirebaseAuth get _auth => FirebaseAuth.instance;

  String? get currentEmail => LocalAuth.currentEmail;

  bool get hasSession => LocalAuth.hasSession;

  Future<void> register({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim();
    if (LocalAuth.enabled) {
      LocalAuth.register(normalizedEmail, password);
      LocalAuth.setSession(normalizedEmail);
      return;
    }
    final credential = await _auth.createUserWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );
    try {
      await credential.user?.sendEmailVerification();
    } catch (error) {
      // Registration still succeeds; the user can resend verification later.
      debugPrint('AuthenticationRepository: verification email failed: $error');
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
      LocalAuth.setSession(normalizedEmail);
      return;
    }
    await _auth.signInWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );
  }

  Future<void> signOut() async {
    LocalAuth.clearSession();
    if (!LocalAuth.enabled) {
      await _auth.signOut();
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    if (LocalAuth.enabled) {
      return;
    }
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  /// Best-effort cleanup used when a profile write fails after the auth
  /// account was created, so registration does not leave a half-created user.
  Future<void> deleteCurrentUser() async {
    if (LocalAuth.enabled) {
      return;
    }
    try {
      await _auth.currentUser?.delete();
    } catch (error) {
      debugPrint('AuthenticationRepository: could not delete user: $error');
    }
  }
}
