import 'dart:async';
import 'dart:io';

import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/account_data_registration.dart';
import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/auth/local_auth.dart';
import 'package:nutrifix/core/data/repositories/authentication_repository.dart';
import 'package:nutrifix/core/data/repositories/user_profile_repository.dart';
import 'package:nutrifix/core/settings/account_data_scope.dart';
import 'package:nutrifix/core/settings/ai_consent.dart';
import 'package:nutrifix/core/settings/local_profile.dart';
import 'package:nutrifix/core/settings/user_data_reset.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/notification/local_notification_service.dart';
import 'package:nutrifix/view/login_and_register/complete_profile_view.dart';
import 'package:nutrifix/view/login_and_register/login_view.dart';
import 'package:nutrifix/view/main_tab/main_tab_view.dart';
import 'package:nutrifix/view/profile/privacy_policy_view.dart';
import 'package:nutrifix/view/profile/profile_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/temp_storage.dart';
import '../../support/pump_app.dart';

const MethodChannel _pathProviderChannel = MethodChannel(
  'plugins.flutter.io/path_provider',
);

/// A repository whose sign-out never succeeds, like an unreachable backend.
class _FailingSignOutRepository extends AuthenticationRepository {
  @override
  Future<void> signOut() async {
    throw StateError('offline');
  }
}

void main() {
  late Directory documents;

  setUpAll(() async {
    await initIsolatedAppStorage('profile_view');
    documents = Directory(
      '${Directory.systemTemp.path}${Platform.pathSeparator}'
      'nutrifix_profile_view_docs',
    );
    if (documents.existsSync()) {
      documents.deleteSync(recursive: true);
    }
    documents.createSync(recursive: true);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      _pathProviderChannel,
      (call) async => documents.path,
    );
  });

  setUp(() async {
    await AppStorage().erase();
    LocalAuth.enabled = true;
    AccountDataRegistry.resetForTest();
    registerAppDependencies();
    registerAccountDataScopes();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    UserDataReset.cancelNotifications = () async {};
    // The sync retries pending pushes; keep them off the real Firestore in
    // tests that do not assert the push itself.
    UserProfileRepository.writeDocument = (collection, uid, data) async {};
  });

  tearDown(() async {
    UserProfileRepository.resetDocumentReader();
    LocalAuth.enabled = false;
    UserDataReset.cancelNotifications = LocalNotificationService.cancelAll;
    UserDataReset.resetConsentCache = AiConsent.resetCache;
    AiConsent.resetCache();
    AccountDataRegistry.resetForTest();
    await AppStorage().erase();
  });

  Widget buildProfile() {
    return MaterialApp(
      navigatorKey: AppRoutes.rootNavigatorKey,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const [Locale('en'), Locale('ar')],
      onGenerateRoute: AppRoutes.routeFor,
      home: const ProfileView(),
    );
  }

  testWidgets('renders profile sections and opens the privacy policy', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(buildProfile());
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Other'), findsOneWidget);

    await tester.ensureVisible(find.text('Privacy Policy'));
    await tester.pump();
    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();

    expect(find.byType(PrivacyPolicyView), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
  });

  testWidgets('missing measurements show Not set, never invented values', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(buildProfile());
    await tester.pump();

    expect(find.text('Not set'), findsNWidgets(3));
    expect(find.text('180 Cm'), findsNothing);
    expect(find.text('60 kg'), findsNothing);
    expect(find.text('20 Years'), findsNothing);
    expect(find.text('65 kg'), findsNothing);
  });

  testWidgets('shows the remote profile after hydration', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    LocalAuth.enabled = false;
    UserProfileRepository.readUid = () => 'uid-1';
    UserProfileRepository.readDocument = (collection, uid) async {
      if (collection == 'users') {
        return <String, dynamic>{'fullName': 'Remote Nour'};
      }
      return <String, dynamic>{'height': '170'};
    };

    await tester.pumpApp(buildProfile());
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();

    expect(find.text('Remote Nour'), findsOneWidget);
    expect(find.text('170 Cm'), findsOneWidget);
  });

  testWidgets('a local profile wins over a newer remote copy', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    LocalAuth.enabled = false;
    UserProfileRepository.readUid = () => 'uid-1';
    await LocalProfile.mergeSaved(
      <String, dynamic>{'fullName': 'Local Nour', 'weight': '70'},
      now: DateTime.utc(2020),
    );
    UserProfileRepository.readDocument = (collection, uid) async {
      return collection == 'users'
          ? <String, dynamic>{
              'fullName': 'Remote Nour',
              'updatedAt': '2030-01-01T00:00:00.000Z',
            }
          : <String, dynamic>{'weight': '99'};
    };

    await tester.pumpApp(buildProfile());
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Local Nour'), findsOneWidget);
    expect(find.text('70 kg'), findsOneWidget);
    expect(find.text('Remote Nour'), findsNothing);
    expect(find.text('99 kg'), findsNothing);
  });

  testWidgets('the local copy shows while the background fetch is pending', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    LocalAuth.enabled = false;
    UserProfileRepository.readUid = () => 'uid-1';
    await LocalProfile.merge(<String, dynamic>{'fullName': 'Local Nour'});
    final gate = Completer<void>();
    UserProfileRepository.readDocument = (collection, uid) async {
      await gate.future;
      return collection == 'users'
          ? <String, dynamic>{'fullName': 'Remote Nour'}
          : <String, dynamic>{'weight': '99'};
    };

    await tester.pumpApp(buildProfile());
    await tester.pump();

    expect(find.text('Local Nour'), findsOneWidget);

    gate.complete();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Local Nour'), findsOneWidget);
    expect(find.text('Remote Nour'), findsNothing);
  });

  testWidgets('offline keeps the local profile visible without an error', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    LocalAuth.enabled = false;
    UserProfileRepository.readUid = () => 'uid-1';
    await LocalProfile.merge(<String, dynamic>{'fullName': 'Offline Nour'});
    UserProfileRepository.readDocument =
        (collection, uid) async => throw StateError('offline');

    await tester.pumpApp(buildProfile());
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Offline Nour'), findsOneWidget);
  });

  testWidgets('empty profile shows Not set for height and weight', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(buildProfile());
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Not set'), findsNWidgets(3));
    expect(find.text('180 Cm'), findsNothing);
    expect(find.text('60 kg'), findsNothing);
    expect(find.text('65 kg'), findsNothing);
  });

  testWidgets('Profile open retries a local push that previously failed', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    LocalAuth.enabled = false;
    UserProfileRepository.readUid = () => 'uid-1';
    await LocalProfile.mergeSaved(
      <String, dynamic>{
        'fullName': 'Local Nour',
        'phoneNumber': '01000000000',
        'email': 'local@example.com',
        'country': 'EG',
        'dateOfBirth': '1996-04-12',
        'weight': '72',
        'height': '170',
      },
      now: DateTime.utc(2026, 11, 26),
    );
    final writes = <String>[];
    UserProfileRepository.writeDocument = (collection, uid, data) async {
      writes.add(collection);
    };
    UserProfileRepository.readDocument = (collection, uid) async => null;

    await tester.pumpApp(buildProfile());
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(writes, containsAll(<String>['users', 'usersExtraInfo']));
  });

  testWidgets('unparseable legacy date of birth shows Not set', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await AppStorage().write('localProfile', <String, dynamic>{
      'fullName': 'Legacy User',
      'dateOfBirth': '12 March 1994',
    });

    await tester.pumpApp(buildProfile());
    await tester.pump();

    expect(find.text('Not set'), findsNWidgets(3));
    expect(find.text('20 Years'), findsNothing);
    expect(find.text('23 Years'), findsNothing);
  });

  testWidgets('the personal data row opens the profile editor in edit mode', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(buildProfile());
    await tester.pump();

    await tester.ensureVisible(find.text('Personal Data'));
    await tester.pump();
    await tester.tap(find.text('Personal Data'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final editor = tester.widget<CompleteProfileView>(
      find.byType(CompleteProfileView),
    );
    expect(editor.mode, CompleteProfileMode.edit);
  });

  testWidgets('back control pops instead of pushing a new main tab', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(buildProfile());
    await tester.pump();

    final backIcon = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName == AppAssets.leftArrowIcon,
    );
    expect(backIcon, findsOneWidget);

    await tester.tap(
      find.ancestor(of: backIcon, matching: find.byType(InkWell)).first,
    );
    await tester.pump();

    expect(find.byType(MainTabView), findsNothing);
    expect(find.text('Profile'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a failed sign out keeps the session and the local data', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    var wipeStarted = false;
    UserDataReset.cancelNotifications = () async {
      wipeStarted = true;
    };
    await AppStorage().write(LocalProfile.storageKey, <String, dynamic>{
      'fullName': 'Keep Me',
    });

    await tester.pumpApp(
      buildProfile(),
      overrides: [
        authenticationRepositoryProvider
            .overrideWithValue(_FailingSignOutRepository()),
      ],
    );
    await tester.pump();

    await tester.ensureVisible(find.text('Log Out'));
    await tester.pump();
    await tester.tap(find.text('Log Out'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Log out?'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(wipeStarted, isFalse);
    expect(AppStorage().read(LocalProfile.storageKey), isNotNull);
    expect(find.byType(LoginView), findsNothing);
    expect(
      find.text('Could not sign out. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('a failed wipe still leaves the app after the session ends', (
    tester,
  ) async {
    // Wide enough for the login form: the test font is much wider than the
    // bundled ones, and this case only cares that the screen is reached.
    tester.view.physicalSize = const Size(1000, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    UserDataReset.cancelNotifications = () async {
      throw PlatformException(code: 'unavailable');
    };

    await tester.pumpApp(buildProfile());
    await tester.pump();

    await tester.ensureVisible(find.text('Log Out'));
    await tester.pump();
    // Signing out and wiping the data touch the real storage files and the
    // documents directory, so the real event loop has to run the handler.
    await tester.runAsync(() async {
      await tester.tap(find.text('Log Out'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('OK'));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(LoginView), findsOneWidget);
    expect(
      find.text('Could not clear your data. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('the notification toggle restores and persists its value', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await AppStorage().write('profileNotificationEnabled', true);

    await tester.pumpApp(buildProfile());
    await tester.pump();

    final toggle = find.byWidgetPredicate(
      (widget) => widget.runtimeType.toString().startsWith(
            'CustomAnimatedToggleSwitch',
          ),
    );
    await tester.ensureVisible(toggle.first);
    await tester.pump();

    dynamic currentValue() =>
        (tester.widget(toggle.first) as dynamic).current as bool;
    expect(currentValue(), isTrue);

    await tester.tap(toggle.first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(currentValue(), isFalse);
    expect(
      AppStorage().read<bool>('profileNotificationEnabled'),
      isFalse,
    );
  });
}
