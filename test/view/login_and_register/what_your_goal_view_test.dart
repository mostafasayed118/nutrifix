import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/settings/local_profile.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';
import 'package:nutrifix/view/login_and_register/welcome_view.dart';
import 'package:nutrifix/view/login_and_register/what_your_goal_view.dart';

import '../../support/pump_app.dart';
import '../../support/temp_storage.dart';

void main() {
  setUpAll(() async {
    await initIsolatedAppStorage('what_your_goal_view');
  });

  setUp(() async {
    await AppStorage().erase();
  });

  testWidgets('confirming the goal replaces the goal route with welcome', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpApp(
      MaterialApp(
        navigatorKey: navigatorKey,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        onGenerateRoute: AppRoutes.routeFor,
        home: const Scaffold(body: Center(child: Text('HOST'))),
      ),
    );
    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(builder: (context) => const WhatYourGoalView()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester
        .tap(find.widgetWithText(MaterialButton, AppLocalizationsEn().confirm));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(WelcomeView), findsOneWidget);
    expect(find.byType(WhatYourGoalView, skipOffstage: false), findsNothing);
  });

  testWidgets('the swiped-to goal is saved to the local profile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpApp(
      MaterialApp(
        navigatorKey: navigatorKey,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        onGenerateRoute: AppRoutes.routeFor,
        home: const Scaffold(body: Center(child: Text('HOST'))),
      ),
    );
    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(builder: (context) => const WhatYourGoalView()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.drag(find.byType(CarouselSlider), const Offset(-350, 0));
    await tester.pumpAndSettle();

    await tester
        .tap(find.widgetWithText(MaterialButton, AppLocalizationsEn().confirm));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(LocalProfile.read()['goal'], 'lean_tone');
    expect(find.byType(WelcomeView), findsOneWidget);
  });
}
