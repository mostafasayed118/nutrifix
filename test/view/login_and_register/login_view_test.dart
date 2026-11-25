import 'package:fitness_workout_app_1/app/composition/app_dependencies.dart';
import 'package:fitness_workout_app_1/core/cache/cache_helper.dart';
import 'package:fitness_workout_app_1/core/data/repositories/authentication_repository.dart';
import 'package:fitness_workout_app_1/core/data/repositories/profile_sync_service.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/login_and_register/login_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/temp_storage.dart';

class _NoopAuthRepository extends AuthenticationRepository {
  int signInCalls = 0;

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    signInCalls++;
  }

  @override
  bool get emailNeedsVerification => false;
}

class _RecordingSyncService extends ProfileSyncService {
  int calls = 0;

  @override
  Future<ProfileSyncResult> sync() async {
    calls++;
    return const ProfileSyncResult(outcome: ProfileSyncOutcome.localKept);
  }
}

void main() {
  setUpAll(() async {
    await initIsolatedGetStorage('login_view');
  });

  setUp(() async {
    await GetStorage().erase();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    Get.reset();
    registerAppDependencies();
    await Get.find<CacheHelper>().init();
  });

  testWidgets('renders the login form without submitting', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: LoginView(),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.welcomeBack), findsOneWidget);
    expect(find.text(AppStrings.emailHint), findsOneWidget);
    expect(find.text(AppStrings.passwordHint), findsOneWidget);
    expect(find.text(AppStrings.login), findsOneWidget);
  });

  testWidgets('a successful sign-in runs the profile sync hook once', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Get.delete<AuthenticationRepository>();
    final auth = _NoopAuthRepository();
    Get.put<AuthenticationRepository>(auth);
    final sync = _RecordingSyncService();
    Get.delete<ProfileSyncService>();
    Get.put<ProfileSyncService>(sync);

    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: LoginView(),
      ),
    );
    await tester.pump();

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'test@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'Secret123');
    await tester.ensureVisible(find.text(AppStrings.login));
    // The login path awaits a real GetStorage write before the sync hook, so
    // the event loop has to run the handler.
    await tester.runAsync(() async {
      await tester.tap(find.text(AppStrings.login));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    expect(auth.signInCalls, 1);
    expect(sync.calls, 1);

    // Unmount the destination and drain its animations and the snackbar timer
    // so the test does not end with pending timers.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 10));
  });
}
