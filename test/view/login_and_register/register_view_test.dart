import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';
import 'package:nutrifix/view/login_and_register/login_view.dart';
import 'package:nutrifix/view/login_and_register/register_view.dart';

import '../../support/pump_app.dart';

void main() {
  testWidgets('renders the registration form', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: RegisterView(),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text(AppLocalizationsEn().createAnAccount), findsOneWidget);
    expect(find.text(AppLocalizationsEn().fulNameHint), findsOneWidget);
    expect(find.text(AppLocalizationsEn().emailHint), findsOneWidget);
    expect(find.text(AppLocalizationsEn().register), findsWidgets);
    expect(find.byType(Form), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(6));
  });

  testWidgets('switching to login replaces the register route', (tester) async {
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
      MaterialPageRoute<void>(builder: (context) => const RegisterView()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester
        .tap(find.widgetWithText(TextButton, AppLocalizationsEn().login));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(find.byType(LoginView), findsOneWidget);
    expect(find.byType(RegisterView, skipOffstage: false), findsNothing);
  });
}
