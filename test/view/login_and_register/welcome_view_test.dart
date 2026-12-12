import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/data/repositories/authentication_repository.dart';
import 'package:nutrifix/core/settings/local_profile.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';
import 'package:nutrifix/view/login_and_register/verify_email_view.dart';
import 'package:nutrifix/view/login_and_register/welcome_view.dart';

import '../../support/pump_app.dart';
import '../../support/temp_storage.dart';

class _UnverifiedAuthRepository extends AuthenticationRepository {
  @override
  Future<bool> refreshEmailVerification() async => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedAppStorage('welcome_view');
  });

  setUp(() async {
    await AppStorage().erase();
  });

  Future<void> pumpWelcome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: WelcomeView(),
      ),
    );
    await tester.pump();
  }

  testWidgets('greets the stored profile name', (tester) async {
    await LocalProfile.save({'fullName': 'Nour'});

    await pumpWelcome(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Welcome, Nour'), findsOneWidget);
    expect(find.text('Mustafa'), findsNothing);
  });

  testWidgets('an unverified user is routed to verify before home', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      MaterialApp(
        navigatorKey: AppRoutes.rootNavigatorKey,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        onGenerateRoute: AppRoutes.routeFor,
        home: const WelcomeView(),
      ),
      overrides: [
        authenticationRepositoryProvider.overrideWithValue(
          _UnverifiedAuthRepository(),
        ),
      ],
    );
    await tester.pump();

    await tester.ensureVisible(find.text(AppLocalizationsEn().goToHome));
    await tester.tap(find.text(AppLocalizationsEn().goToHome));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(find.byType(VerifyEmailView), findsOneWidget);

    await tester.tap(find.byKey(const Key('verifyEmailBack')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(WelcomeView), findsOneWidget);
    expect(
      find.text('Please verify your email to continue'),
      findsOneWidget,
    );
  });

  testWidgets('uses a generic greeting without a stored name', (tester) async {
    await pumpWelcome(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Welcome'), findsOneWidget);
    expect(find.textContaining('Mustafa'), findsNothing);
  });
}
