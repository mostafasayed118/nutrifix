import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/water_tracker/water_tracker_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import '../../support/pump_app.dart';

void main() {
  setUp(registerAppDependencies);

  testWidgets('adds a glass and shows the new total', (tester) async {
    await tester.pumpApp(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: WaterTrackerView(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 10));

    expect(find.text('0.0 Liters'), findsOneWidget);

    await tester.tap(find.text('+250 ml'));
    await tester.pump();

    expect(find.text('0.3 Liters'), findsOneWidget);
  });
}
