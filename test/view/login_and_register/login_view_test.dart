import 'package:fitness_workout_app_1/app/composition/app_dependencies.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/login_and_register/login_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  setUp(() {
    Get.reset();
    registerAppDependencies();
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
}
