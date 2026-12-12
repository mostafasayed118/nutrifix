import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/reminder/home_page_reminder.dart';
import 'package:nutrifix/view/reminder/success_screen/success_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('success replaces itself with the reminder list', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});

    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: SuccessScreen(),
      ),
    );
    await tester.pump();

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(find.byType(HomePageReminder), findsOneWidget);
    expect(find.byType(SuccessScreen, skipOffstage: false), findsNothing);
  });

  testWidgets('cancels the navigation timer when disposed early', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});

    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: SuccessScreen(),
      ),
    );
    await tester.pump();

    // Dispose before the 2200ms timer fires. Ending the test here fails
    // teardown with a pending-timer error if the timer is never cancelled.
    await tester.pumpApp(const SizedBox());
    expect(find.byType(SuccessScreen), findsNothing);
  });
}
