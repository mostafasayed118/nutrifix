import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/data/repositories/authentication_repository.dart';
import 'package:nutrifix/core/data/repositories/profile_sync_service.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/login_and_register/login_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/pump_app.dart';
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
  });

  Future<void> pumpLogin(
    WidgetTester tester, {
    List<Override> overrides = const <Override>[],
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(overrides: overrides);
    addTearDown(container.dispose);
    await tester.runAsync(() => container.read(cacheHelperProvider).init());

    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: LoginView(),
      ),
      container: container,
    );
    await tester.pump();
  }

  testWidgets('renders the login form without submitting', (tester) async {
    await pumpLogin(tester);

    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.welcomeBack), findsOneWidget);
    expect(find.text(AppStrings.emailHint), findsOneWidget);
    expect(find.text(AppStrings.passwordHint), findsOneWidget);
    expect(find.text(AppStrings.login), findsOneWidget);
  });

  testWidgets('a successful sign-in runs the profile sync hook once', (
    tester,
  ) async {
    final auth = _NoopAuthRepository();
    final sync = _RecordingSyncService();

    await pumpLogin(
      tester,
      overrides: [
        authenticationRepositoryProvider.overrideWithValue(auth),
        profileSyncServiceProvider.overrideWithValue(sync),
      ],
    );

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
    await tester.pumpApp(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 10));
  });
}
