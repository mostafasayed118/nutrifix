import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/auth/local_auth.dart';
import 'package:nutrifix/core/data/repositories/authentication_repository.dart';
import 'package:nutrifix/core/settings/user_data_reset.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/app_logger.dart';

/// What the controller is doing right now, for observers that want a busy
/// signal. The flows themselves report their outcome through their return
/// value.
enum AuthFlowStatus { idle, signingIn, signingOut }

/// Outcome of [AuthController.signIn].
///
/// The view maps each variant to its navigation or message; the controller
/// never touches the UI.
sealed class SignInResult {
  const SignInResult();
}

/// Signed in, and the address is verified (or verification does not apply):
/// the session may continue into the app.
final class SignInAuthenticated extends SignInResult {
  const SignInAuthenticated();
}

/// Signed in but the address is still unverified: the caller must run the
/// verification gate before the session continues.
final class SignInNeedsVerification extends SignInResult {
  const SignInNeedsVerification();
}

/// Sign-in failed; [reason] selects the user-facing message.
final class SignInFailure extends SignInResult {
  const SignInFailure(this.reason);

  final SignInFailureReason reason;
}

/// Why a sign-in failed. The message itself stays in the view, where the
/// localized strings live.
enum SignInFailureReason {
  /// The email/password pair is wrong or unknown.
  invalidCredentials,

  /// Anything else (network, quota, disabled account, offline store...).
  couldNotSignIn,
}

/// Outcome of [AuthController.signOutAndWipe].
sealed class LogoutResult {
  const LogoutResult();
}

/// The session ended and the local account data was cleared.
final class LogoutCompleted extends LogoutResult {
  const LogoutCompleted();
}

/// The session ended but the wipe reported failures. The caller still leaves
/// the screen, because the account is no longer signed in.
final class LogoutWipeFailed extends LogoutResult {
  const LogoutWipeFailed();
}

/// Sign-out failed: the session and the local data are untouched.
final class LogoutSignOutFailed extends LogoutResult {
  const LogoutSignOutFailed();
}

/// The wipe performed on logout.
///
/// A provider so controller tests can override the operation instead of
/// standing up the whole account-data registry.
final Provider<Future<void> Function()> userDataResetProvider =
    Provider<Future<void> Function()>((ref) => UserDataReset.clear);

final NotifierProvider<AuthController, AuthFlowStatus> authControllerProvider =
    NotifierProvider<AuthController, AuthFlowStatus>(AuthController.new);

/// Orchestrates the auth flows that used to live in widget callbacks.
///
/// The controller owns the repository calls, the post-auth bookkeeping and
/// the exception-to-result mapping; the views keep only navigation and the
/// feedback they render from the returned result.
class AuthController extends Notifier<AuthFlowStatus> {
  @override
  AuthFlowStatus build() => AuthFlowStatus.idle;

  AuthenticationRepository get _auth =>
      ref.read(authenticationRepositoryProvider);

  /// Signs in, records the onboarding flag and reports whether the caller
  /// must run the verification gate first.
  ///
  /// The flag write happens before the gate, exactly like the original view
  /// cascade, and never turns a good sign-in into a reported failure.
  Future<SignInResult> signIn({
    required String email,
    required String password,
  }) async {
    state = AuthFlowStatus.signingIn;
    try {
      try {
        await _auth.signIn(email: email, password: password);
      } on FirebaseAuthException catch (error) {
        const Set<String> invalidCredentials = <String>{
          'user-not-found',
          'wrong-password',
          'invalid-credential',
        };
        return SignInFailure(
          invalidCredentials.contains(error.code)
              ? SignInFailureReason.invalidCredentials
              : SignInFailureReason.couldNotSignIn,
        );
      } on LocalAuthException catch (error) {
        AppLogger.error('AuthController.signIn', error);
        return SignInFailure(
          error.message == 'Wrong email or password'
              ? SignInFailureReason.invalidCredentials
              : SignInFailureReason.couldNotSignIn,
        );
      } catch (error) {
        AppLogger.error('AuthController.signIn', error);
        return const SignInFailure(SignInFailureReason.couldNotSignIn);
      }
      final bool needsVerification = _auth.emailNeedsVerification;
      try {
        await ref.read(storageProvider).setRaw(
              AppConstants.onBoardingkey,
              true,
            );
      } catch (error) {
        AppLogger.error('AuthController.saveVisited', error);
      }
      return needsVerification
          ? const SignInNeedsVerification()
          : const SignInAuthenticated();
    } finally {
      if (ref.mounted) {
        state = AuthFlowStatus.idle;
      }
    }
  }

  /// Ends the session held at the verification gate.
  ///
  /// Best-effort: a failing sign-out is logged and the caller still tells the
  /// user to verify.
  Future<void> signOutUnverified() async {
    try {
      await _auth.signOut();
    } catch (error) {
      AppLogger.error('AuthController.signOutUnverified', error);
    }
  }

  /// Adopts the remote profile after a successful sign-in.
  ///
  /// Best-effort: failures are silent and never block navigation.
  /// Phase 5: the saved plans sync right after the profile, under the
  /// same local-wins rule, so a fresh sign-in on a new device restores
  /// the plans and a returning user pushes local ones. Each sync is
  /// guarded separately so a profile failure never skips the plans.
  Future<void> syncProfile() async {
    try {
      await ref.read(profileSyncServiceProvider).sync();
    } catch (error) {
      AppLogger.error('AuthController.profileSync', error);
    }
    try {
      await ref.read(planSyncServiceProvider).syncPlans();
    } catch (error) {
      AppLogger.error('AuthController.planSync', error);
    }
  }

  /// Signs out, then wipes the local account data.
  ///
  /// The session goes first: if sign-out fails the user is still signed in,
  /// and wiping the device would delete this account's data from a device
  /// that keeps the account live.
  Future<LogoutResult> signOutAndWipe() async {
    state = AuthFlowStatus.signingOut;
    try {
      try {
        await _auth.signOut();
      } catch (error) {
        AppLogger.error('AuthController.signOut', error);
        return const LogoutSignOutFailed();
      }
      try {
        await ref.read(userDataResetProvider)();
      } catch (error) {
        // The session is already terminated, so the caller must leave the
        // screen even when the wipe only reported partial failures.
        AppLogger.error('AuthController.clearUserData', error);
        return const LogoutWipeFailed();
      }
      return const LogoutCompleted();
    } finally {
      if (ref.mounted) {
        state = AuthFlowStatus.idle;
      }
    }
  }
}
