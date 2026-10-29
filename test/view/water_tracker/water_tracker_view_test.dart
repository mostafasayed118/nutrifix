import 'package:fitness_workout_app_1/app/composition/app_dependencies.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/water_tracker/water_tracker_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  setUp(registerAppDependencies);

  testWidgets('adds a glass and shows the new total', (tester) async {
    await tester.pumpWidget(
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
