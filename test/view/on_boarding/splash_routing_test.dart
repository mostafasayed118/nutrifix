import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/auth/local_auth.dart';
import 'package:nutrifix/core/data/repositories/authentication_repository.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/login_and_register/login_view.dart';
import 'package:nutrifix/view/main_tab/main_tab_view.dart';
import 'package:nutrifix/view/on_boarding/splash_view.dart';
import 'package:nutrifix/view/on_boarding/started_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/pump_app.dart';
import '../../support/temp_storage.dart';

class _UnverifiedAuthRepository extends AuthenticationRepository {
  @override
  Future<bool> refreshEmailVerification() async => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final initialLocalAuthEnabled = LocalAuth.enabled;

  setUpAll(() async {
    await initIsolatedAppStorage('splash_routing');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage().erase();
    LocalAuth.enabled = false;
  });

  tearDown(() {
    LocalAuth.enabled = initialLocalAuthEnabled;
  });

  Future<void> pumpSplash(
    WidgetTester tester, {
    List<Override> overrides = const <Override>[],
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    registerAppDependencies();
    final container = ProviderContainer(overrides: overrides);
    addTearDown(container.dispose);
    await tester.runAsync(() => container.read(storageProvider).ensureReady());

    await tester.pumpApp(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        onGenerateRoute: AppRoutes.routeFor,
        routes: AppRoutes.legacyRoutes,
        initialRoute: AppRoutes.splash,
      ),
      container: container,
    );
    await tester.pump();
    // splash_view.dart routes from a 700ms Timer, then the route transition
    // (300ms) runs before the splash leaves the tree.
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
  }

  testWidgets('splash routes a signed-in session to MainTabView', (
    tester,
  ) async {
    LocalAuth.enabled = true;
    await LocalAuth.setSession('signed-in@example.com');

    await pumpSplash(tester);

    expect(LocalAuth.hasSession, isTrue);
    expect(find.byType(MainTabView), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('splash routes an unverified session to LoginView', (
    tester,
  ) async {
    LocalAuth.enabled = true;
    await LocalAuth.setSession('unverified@example.com');
    // The repository fake stands in for the Firebase session check, which
    // is where the gate lives; the local session only proves a sign-in.

    await pumpSplash(
      tester,
      overrides: [
        authenticationRepositoryProvider.overrideWithValue(
          _UnverifiedAuthRepository(),
        ),
      ],
    );

    expect(find.byType(LoginView), findsOneWidget);
    expect(find.byType(MainTabView), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('splash routes a returning visitor to LoginView', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      AppStrings.onBoardingkey: true,
    });

    await pumpSplash(tester);

    expect(LocalAuth.hasSession, isFalse);
    expect(find.byType(LoginView), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('splash routes a first-time visitor to StartedView', (
    tester,
  ) async {
    await pumpSplash(tester);

    expect(LocalAuth.hasSession, isFalse);
    expect(find.byType(StartedView), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
