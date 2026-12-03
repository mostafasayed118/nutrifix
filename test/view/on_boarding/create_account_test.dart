import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/login_and_register/login_view.dart';
import 'package:nutrifix/view/login_and_register/register_view.dart';
import 'package:nutrifix/view/on_boarding/create_acc.dart';
import 'package:nutrifix/widget/normal_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import '../../support/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.reset();
  });

  Future<void> pumpCreateAccount(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      GetMaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        getPages: AppRoutes.pages,
        routes: AppRoutes.legacyRoutes,
        home: const CreateAccount(),
      ),
    );
    await tester.pump();
  }

  testWidgets(
      'Create Account chooser shows both buttons with the exact ARB labels', (
    tester,
  ) async {
    await pumpCreateAccount(tester);

    expect(AppStrings.createAccount, 'Create Account');
    expect(AppStrings.login, 'Login');
    expect(
      find.widgetWithText(NormalButton, AppStrings.createAccount),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(NormalButton, AppStrings.login),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping Create Account opens RegisterView', (tester) async {
    await pumpCreateAccount(tester);

    await tester.tap(
      find.widgetWithText(NormalButton, AppStrings.createAccount),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(RegisterView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping Login opens LoginView', (tester) async {
    await pumpCreateAccount(tester);

    await tester.tap(find.widgetWithText(NormalButton, AppStrings.login));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(LoginView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
