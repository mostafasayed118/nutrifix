import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/auth/local_auth.dart';
import 'package:nutrifix/core/data/repositories/authentication_repository.dart';
import 'package:nutrifix/core/data/repositories/user_profile_repository.dart';
import 'package:nutrifix/core/settings/local_profile.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';
import 'package:nutrifix/view/login_and_register/complete_profile_view.dart';
import 'package:nutrifix/view/login_and_register/register_view.dart';

import '../support/pump_app.dart';
import '../support/temp_storage.dart';

const String _fullName = 'Yara Hassan';
const String _phone = '01012345678';
const String _email = 'yara.flow@test.local';
const String _country = 'Egypt';
const String _password = 'Password1!';

/// Counts the rollback call the screen makes when the profile write fails, and
/// still runs the production implementation.
class _SpyAuthenticationRepository extends AuthenticationRepository {
  int deleteCurrentUserCalls = 0;

  @override
  Future<void> deleteCurrentUser() {
    deleteCurrentUserCalls++;
    return super.deleteCurrentUser();
  }
}

/// Simulates the double failure from P29: the session save failed and
/// the rollback failed too, so the repository reports that the account
/// exists and the user must sign in with it.
class _SignInRequiredAuthRepository extends AuthenticationRepository {
  @override
  Future<void> register({
    required String email,
    required String password,
  }) async {
    throw AccountCreatedSignInRequiredException(
      'Your account was created, but it could not be signed in on this '
      'device. Please sign in with your email and password.',
    );
  }
}

/// Fails the profile write so `RegisterView` takes its rollback `catch`.
class _FailingUserProfileRepository extends UserProfileRepository {
  int saveAccountCalls = 0;

  @override
  Future<void> saveAccount({
    required String fullName,
    required String phoneNumber,
    required String email,
    required String country,
  }) async {
    saveAccountCalls++;
    throw StateError('forced profile write failure');
  }
}

Widget _host(Widget home) {
  return MaterialApp(
    navigatorKey: AppRoutes.rootNavigatorKey,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    onGenerateRoute: AppRoutes.routeFor,
    home: home,
  );
}

/// Types [value] into the form field whose hint is [hint].
///
/// The hint is the shared [AppStrings] getter the screen itself uses, so a
/// renamed field breaks this helper instead of silently matching nothing.
Future<void> _enter(
  WidgetTester tester,
  String hint,
  String value,
) async {
  final field = find.widgetWithText(TextFormField, hint);
  expect(field, findsOneWidget, reason: 'no field with hint "$hint"');
  await tester.enterText(field, value);
  await tester.pump();
}

Future<void> _fillValidForm(WidgetTester tester) async {
  await _enter(tester, AppLocalizationsEn().fulNameHint, _fullName);
  await _enter(tester, AppLocalizationsEn().phoneHint, _phone);
  await _enter(tester, AppLocalizationsEn().emailHint, _email);
  await _enter(tester, AppLocalizationsEn().countryhint, _country);
  await _enter(tester, AppLocalizationsEn().passwordHint, _password);
  await _enter(tester, AppLocalizationsEn().confirmPasswordHint, _password);
}

/// Taps Register and walks the bounded frame steps the async submit needs.
///
/// The submit is a chain of microtasks, and a route swap needs one extra frame
/// after its transition to drop the replaced route — hence the frame loop
/// instead of a single timed pump (and never `pumpAndSettle`, which would wait
/// out the SnackBar timer).
Future<void> _submit(WidgetTester tester, AppLocalizationsEn l10n) async {
  final button = find.widgetWithText(MaterialButton, l10n.register);
  expect(button, findsOneWidget);
  await tester.tap(button);
  await tester.pump();
  for (var frame = 0; frame < 8; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final l10n = AppLocalizationsEn();
  late bool initialLocalAuthEnabled;

  setUpAll(() async {
    await initIsolatedAppStorage('registration_flow');
  });

  setUp(() async {
    initialLocalAuthEnabled = LocalAuth.enabled;
    LocalAuth.enabled = true;
    await AppStorage().erase();
  });

  tearDown(() {
    LocalAuth.enabled = initialLocalAuthEnabled;
  });

  testWidgets(
      'register creates the account, writes the profile and lands on '
      'CompleteProfileView', (tester) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(_host(const RegisterView()));
    await tester.pump();
    expect(find.byType(RegisterView), findsOneWidget);

    await _fillValidForm(tester);
    await _submit(tester, l10n);

    expect(find.byType(CompleteProfileView), findsOneWidget);
    expect(find.byType(RegisterView, skipOffstage: false), findsNothing);

    expect(LocalAuth.hasSession, isTrue);
    expect(LocalAuth.currentEmail, _email);
    expect(LocalProfile.read()['fullName'], _fullName);
    expect(LocalProfile.read()['email'], _email);

    // Drain the success SnackBar timer so the test ends with no pending timer.
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 500));
  });

  testWidgets(
      'a failed profile write keeps the user on RegisterView, shows the '
      'failure SnackBar and runs the rollback', (tester) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final auth = _SpyAuthenticationRepository();
    final profile = _FailingUserProfileRepository();

    await tester.pumpApp(
      _host(const RegisterView()),
      overrides: [
        authenticationRepositoryProvider.overrideWithValue(auth),
        userProfileRepositoryProvider.overrideWithValue(profile),
      ],
    );
    await tester.pump();

    await _fillValidForm(tester);
    await _submit(tester, l10n);

    // The route stays put: no onboarding jump on a failed profile write.
    expect(find.byType(RegisterView), findsOneWidget);
    expect(find.byType(CompleteProfileView, skipOffstage: false), findsNothing);

    // The screen's catch performed the rollback it is responsible for.
    expect(profile.saveAccountCalls, 1);
    expect(auth.deleteCurrentUserCalls, 1);

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text(l10n.registerCouldNotCreate), findsOneWidget);

    // The rollback deletes the local account and clears the session, so the
    // half-created user is gone instead of left signed in.
    expect(LocalAuth.hasSession, isFalse);
    expect(LocalAuth.currentEmail, isNull);

    // The account itself was removed: the same email can register again.
    await LocalAuth.register(_email, _password);
    expect(LocalAuth.validate(_email, _password), isTrue);

    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 500));
  });

  testWidgets(
      'when the account exists but could not be signed in, the screen '
      'says the account already exists instead of asking for a retry',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      _host(const RegisterView()),
      overrides: [
        authenticationRepositoryProvider
            .overrideWithValue(_SignInRequiredAuthRepository()),
      ],
    );
    await tester.pump();

    await _fillValidForm(tester);
    await _submit(tester, l10n);

    expect(find.byType(RegisterView), findsOneWidget);
    expect(find.byType(CompleteProfileView, skipOffstage: false), findsNothing);

    // The account exists, so "try again" would be a dead end: the
    // screen points at the existing account instead.
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text(l10n.emailAlreadyInUseMessage), findsOneWidget);
    expect(find.text(l10n.registerCouldNotCreate), findsNothing);

    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 500));
  });
}
