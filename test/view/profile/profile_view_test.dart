import 'package:fitness_workout_app_1/app/composition/app_dependencies.dart';
import 'package:fitness_workout_app_1/core/auth/local_auth.dart';
import 'package:fitness_workout_app_1/core/data/repositories/user_profile_repository.dart';
import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/login_and_register/complete_profile_view.dart';
import 'package:fitness_workout_app_1/view/main_tab/main_tab_view.dart';
import 'package:fitness_workout_app_1/view/profile/privacy_policy_view.dart';
import 'package:fitness_workout_app_1/view/profile/profile_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../support/temp_storage.dart';

void main() {
  setUpAll(() async {
    await initIsolatedGetStorage('profile_view');
  });

  setUp(() async {
    await GetStorage().erase();
    LocalAuth.enabled = true;
    Get.reset();
    registerAppDependencies();
  });

  tearDown(() async {
    UserProfileRepository.resetDocumentReader();
    LocalAuth.enabled = false;
    await GetStorage().erase();
  });

  Widget buildProfile() {
    return const GetMaterialApp(
      locale: Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: [Locale('en'), Locale('ar')],
      home: ProfileView(),
    );
  }

  testWidgets('renders profile sections and opens the privacy policy', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(buildProfile());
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

    await tester.pumpWidget(buildProfile());
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();

    expect(find.text('Remote Nour'), findsOneWidget);
    expect(find.text('170 Cm'), findsOneWidget);
  });

  testWidgets('unparseable legacy date of birth shows the unknown marker', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await GetStorage().write('localProfile', <String, dynamic>{
      'fullName': 'Legacy User',
      'dateOfBirth': '12 March 1994',
    });

    await tester.pumpWidget(buildProfile());
    await tester.pump();

    expect(find.text('—'), findsOneWidget);
    expect(find.text('23 Years'), findsNothing);
  });

  testWidgets('the personal data row opens the profile editor in edit mode', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(buildProfile());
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

    await tester.pumpWidget(buildProfile());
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
}
