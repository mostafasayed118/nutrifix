import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/core/data/repositories/authentication_repository.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/login_and_register/complete_profile_view.dart';
import 'package:nutrifix/view/login_and_register/login_view.dart';
import 'package:nutrifix/view/login_and_register/register_view.dart';
import 'package:nutrifix/view/login_and_register/verify_email_view.dart';
import 'package:nutrifix/view/login_and_register/welcome_view.dart';
import 'package:nutrifix/view/login_and_register/what_your_goal_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/temp_storage.dart';

Future<void> _loadPoppins() async {
  final loader = FontLoader('Poppins');
  for (final file in const [
    'assets/font/Poppins-Regular.ttf',
    'assets/font/Poppins-Medium.ttf',
    'assets/font/Poppins-Bold.ttf',
  ]) {
    final bytes = File(file).readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

class _FakeVerificationRepository extends AuthenticationRepository {
  @override
  Future<void> resendVerificationEmail() async {}
}

Future<void> _pumpAt2x(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    GetMaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(2.0),
          ),
          child: page,
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));

  expect(tester.takeException(), isNull);
}

void main() {
  setUpAll(() async {
    await initIsolatedGetStorage('auth_text_scale');
    await _loadPoppins();
  });

  setUp(() async {
    await GetStorage().erase();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    Get.reset();
    registerAppDependencies();
  });

  testWidgets('welcome renders at 2.0 text scale', (tester) async {
    await _pumpAt2x(tester, const WelcomeView());
  });

  testWidgets('goal picker renders at 2.0 text scale', (tester) async {
    await _pumpAt2x(tester, WhatYourGoalView());
    expect(find.text(AppStrings.confirm), findsOneWidget);
  });

  testWidgets('login renders at 2.0 text scale', (tester) async {
    await _pumpAt2x(tester, const LoginView());
  });

  testWidgets('register renders at 2.0 text scale', (tester) async {
    await _pumpAt2x(tester, const RegisterView());
  });

  testWidgets('verify email renders at 2.0 text scale', (tester) async {
    await _pumpAt2x(
      tester,
      VerifyEmailView(repository: _FakeVerificationRepository()),
    );
  });

  testWidgets('complete profile renders at 2.0 text scale', (tester) async {
    await _pumpAt2x(tester, const CompleteProfileView());
  });
}
