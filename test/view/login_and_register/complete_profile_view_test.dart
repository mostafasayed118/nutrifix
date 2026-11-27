import 'package:fitness_workout_app_1/app/app_routes.dart';
import 'package:fitness_workout_app_1/app/composition/app_dependencies.dart';
import 'package:fitness_workout_app_1/core/auth/local_auth.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/login_and_register/complete_profile_view.dart';
import 'package:fitness_workout_app_1/view/login_and_register/what_your_goal_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../support/temp_storage.dart';

Future<void> _fillForm(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).at(0), 'Male');
  await tester.enterText(find.byType(TextFormField).at(2), '72');
  await tester.enterText(find.byType(TextFormField).at(3), '175');
  await tester.tap(find.byType(TextFormField).at(1));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initIsolatedGetStorage('complete_profile_view');
  });

  setUp(() async {
    await GetStorage().erase();
    Get.reset();
    registerAppDependencies();
    LocalAuth.enabled = true;
  });

  tearDown(() {
    LocalAuth.enabled = false;
  });

  testWidgets('shows a back app bar when pushed and pops to the host', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: const Scaffold(body: Center(child: Text('HOST'))),
      ),
    );
    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (context) => const CompleteProfileView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(AppBar), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(find.text('HOST'), findsOneWidget);
    expect(find.byType(CompleteProfileView), findsNothing);
  });

  testWidgets('date of birth opens a date picker and stores an ISO date', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: CompleteProfileView(),
      ),
    );
    await tester.pump();

    await tester.tap(find.byType(TextFormField).at(1));
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    final field = tester.widget<TextFormField>(
      find.byType(TextFormField).at(1),
    );
    expect(field.controller!.text, matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')));
  });

  testWidgets('edit mode saves and pops with true instead of onboarding', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final navigatorKey = GlobalKey<NavigatorState>();
    bool? popResult;
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: const Scaffold(body: Center(child: Text('HOST'))),
      ),
    );
    navigatorKey.currentState!
        .push<bool>(
          MaterialPageRoute<bool>(
            builder: (context) =>
                const CompleteProfileView(mode: CompleteProfileMode.edit),
          ),
        )
        .then((value) => popResult = value);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await _fillForm(tester);
    await tester.ensureVisible(find.text(AppStrings.done));
    await tester.tap(find.text(AppStrings.done));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(popResult, isTrue);
    expect(find.byType(WhatYourGoalView, skipOffstage: false), findsNothing);
    expect(find.text('HOST'), findsOneWidget);
  });

  testWidgets('onboarding mode still continues to the goal step', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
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
      MaterialPageRoute<void>(
        builder: (context) => const CompleteProfileView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await _fillForm(tester);
    await tester.ensureVisible(find.text(AppStrings.next));
    await tester.tap(find.text(AppStrings.next));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(find.byType(WhatYourGoalView), findsOneWidget);
    expect(find.text('HOST'), findsNothing);
  });
}
