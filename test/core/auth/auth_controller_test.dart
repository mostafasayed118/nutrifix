import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/auth/auth_controller.dart';
import 'package:nutrifix/core/cache/cache_helper.dart';
import 'package:nutrifix/core/data/repositories/authentication_repository.dart';
import 'package:nutrifix/core/data/repositories/profile_sync_service.dart';
import 'package:nutrifix/core/utils/app_strings.dart';

class _FakeAuthRepository extends AuthenticationRepository {
  Object? signInError;
  Object? signOutError;
  bool needsVerification = false;
  int signInCalls = 0;
  int signOutCalls = 0;

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    final Object? error = signInError;
    if (error != null) {
      throw error;
    }
  }

  @override
  bool get emailNeedsVerification => needsVerification;

  @override
  Future<void> signOut() async {
    signOutCalls++;
    final Object? error = signOutError;
    if (error != null) {
      throw error;
    }
  }
}

class _RecordingCache extends CacheHelper {
  final Map<String, dynamic> writes = <String, dynamic>{};

  @override
  Future<bool> saveData({required String key, required dynamic value}) async {
    writes[key] = value;
    return true;
  }
}

class _RecordingSync extends ProfileSyncService {
  int calls = 0;
  Object? error;

  @override
  Future<ProfileSyncResult> sync() async {
    calls++;
    final Object? failure = error;
    if (failure != null) {
      throw failure;
    }
    return const ProfileSyncResult(outcome: ProfileSyncOutcome.localKept);
  }
}

void main() {
  late _FakeAuthRepository auth;
  late _RecordingCache cache;
  late _RecordingSync sync;
  late int wipeCalls;
  late Object? wipeError;
  late ProviderContainer container;

  setUp(() {
    auth = _FakeAuthRepository();
    cache = _RecordingCache();
    sync = _RecordingSync();
    wipeCalls = 0;
    wipeError = null;
    container = ProviderContainer(
      overrides: [
        authenticationRepositoryProvider.overrideWithValue(auth),
        cacheHelperProvider.overrideWithValue(cache),
        profileSyncServiceProvider.overrideWithValue(sync),
        userDataResetProvider.overrideWithValue(() async {
          wipeCalls++;
          final Object? error = wipeError;
          if (error != null) {
            throw error;
          }
        }),
      ],
    );
    addTearDown(container.dispose);
  });

  AuthController controller() =>
      container.read(authControllerProvider.notifier);

  test('a successful sign-in is authenticated and records onboarding',
      () async {
    final SignInResult result = await controller().signIn(
      email: 'test@example.com',
      password: 'Secret123',
    );

    expect(result, isA<SignInAuthenticated>());
    expect(auth.signInCalls, 1);
    expect(cache.writes[AppStrings.onBoardingkey], isTrue);
    expect(container.read(authControllerProvider), AuthFlowStatus.idle);
  });

  test('an unverified sign-in reports the gate and still records onboarding',
      () async {
    auth.needsVerification = true;

    final SignInResult result = await controller().signIn(
      email: 'test@example.com',
      password: 'Secret123',
    );

    expect(result, isA<SignInNeedsVerification>());
    expect(cache.writes[AppStrings.onBoardingkey], isTrue);
  });

  test('bad credentials map to invalidCredentials', () async {
    auth.signInError = FirebaseAuthException(code: 'wrong-password');

    final SignInResult result = await controller().signIn(
      email: 'test@example.com',
      password: 'nope',
    );

    expect(result, isA<SignInFailure>());
    expect(
      (result as SignInFailure).reason,
      SignInFailureReason.invalidCredentials,
    );
    expect(cache.writes, isEmpty);
  });

  test('other auth errors map to couldNotSignIn', () async {
    auth.signInError = FirebaseAuthException(code: 'network-request-failed');

    final SignInResult result = await controller().signIn(
      email: 'test@example.com',
      password: 'Secret123',
    );

    expect(
      (result as SignInFailure).reason,
      SignInFailureReason.couldNotSignIn,
    );
  });

  test('non-auth errors map to couldNotSignIn', () async {
    auth.signInError = StateError('offline');

    final SignInResult result = await controller().signIn(
      email: 'test@example.com',
      password: 'Secret123',
    );

    expect(
      (result as SignInFailure).reason,
      SignInFailureReason.couldNotSignIn,
    );
  });

  test('signOutUnverified swallows a failing sign-out', () async {
    auth.signOutError = StateError('offline');

    await controller().signOutUnverified();

    expect(auth.signOutCalls, 1);
  });

  test('syncProfile swallows a failing sync', () async {
    sync.error = StateError('offline');

    await controller().syncProfile();

    expect(sync.calls, 1);
  });

  test('a failed sign-out keeps the session and skips the wipe', () async {
    auth.signOutError = StateError('offline');

    final LogoutResult result = await controller().signOutAndWipe();

    expect(result, isA<LogoutSignOutFailed>());
    expect(auth.signOutCalls, 1);
    expect(wipeCalls, 0);
  });

  test('a failed wipe is reported after the session already ended', () async {
    wipeError = StateError('partial wipe');

    final LogoutResult result = await controller().signOutAndWipe();

    expect(result, isA<LogoutWipeFailed>());
    expect(auth.signOutCalls, 1);
    expect(wipeCalls, 1);
  });

  test('a completed sign-out wipes once and returns completed', () async {
    final LogoutResult result = await controller().signOutAndWipe();

    expect(result, isA<LogoutCompleted>());
    expect(auth.signOutCalls, 1);
    expect(wipeCalls, 1);
    expect(container.read(authControllerProvider), AuthFlowStatus.idle);
  });
}
