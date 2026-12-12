import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';
import 'package:nutrifix/view/on_boarding/create_account.dart';
import 'package:nutrifix/view/on_boarding/on_boarding_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const expectedTitles = <String>[
    'Track Your Goal',
    'Get Burn',
    'Eat Well',
    'Drink Water',
  ];

  setUp(() {});

  Future<void> pumpOnboarding(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        onGenerateRoute: AppRoutes.routeFor,
        routes: AppRoutes.legacyRoutes,
        home: const OnBoardingView(),
      ),
    );
    await tester.pump();
  }

  Future<void> tapNext(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.navigate_next));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump();
  }

  test('onboarding titles resolve to the exact English ARB strings', () {
    expect(<String>[
      AppLocalizationsEn().onboardingTitleOne,
      AppLocalizationsEn().onboardingTitleTwo,
      AppLocalizationsEn().onboardingTitleThree,
      AppLocalizationsEn().onboardingTitleFour,
    ], expectedTitles);
  });

  testWidgets('onboarding shows the four expected page titles in order', (
    tester,
  ) async {
    await pumpOnboarding(tester);

    expect(find.text(expectedTitles[0]), findsWidgets);
    for (var index = 1; index < expectedTitles.length; index++) {
      await tapNext(tester);
      expect(find.text(expectedTitles[index]), findsWidgets);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Skip leaves onboarding for the Create Account chooser', (
    tester,
  ) async {
    await pumpOnboarding(tester);

    expect(find.text(AppLocalizationsEn().skip), findsOneWidget);
    await tester.tap(find.text(AppLocalizationsEn().skip));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(CreateAccount), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'next advances through the pages then opens Create Account on the last page',
    (tester) async {
      await pumpOnboarding(tester);

      for (var index = 1; index < expectedTitles.length; index++) {
        await tapNext(tester);
        expect(find.text(expectedTitles[index]), findsWidgets);
      }

      await tester.tap(find.byIcon(Icons.navigate_next));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(CreateAccount), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('finishing onboarding persists the visited flag', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await pumpOnboarding(tester);

    await tester.runAsync(() async {
      await tester.tap(find.text(AppLocalizationsEn().skip));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool(AppConstants.onBoardingkey), isTrue);
    expect(find.byType(CreateAccount), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
