import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/login_and_register/welcome_view.dart';
import 'package:nutrifix/view/login_and_register/what_your_goal_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import '../../support/pump_app.dart';

void main() {
  testWidgets('confirming the goal replaces the goal route with welcome', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpApp(
      GetMaterialApp(
        navigatorKey: navigatorKey,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        getPages: AppRoutes.pages,
        home: const Scaffold(body: Center(child: Text('HOST'))),
      ),
    );
    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(builder: (context) => WhatYourGoalView()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.widgetWithText(MaterialButton, AppStrings.confirm));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(WelcomeView), findsOneWidget);
    expect(find.byType(WhatYourGoalView, skipOffstage: false), findsNothing);
  });
}
