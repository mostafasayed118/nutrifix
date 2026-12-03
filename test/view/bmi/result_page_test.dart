import 'package:nutrifix/core/controller/bmi_controller.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/bmi/result_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import '../../support/pump_app.dart';

void main() {
  testWidgets('ResultPage renders the calculated BMI without exceptions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2700);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(bmiProvider.notifier);
    controller
      ..setWeight(70)
      ..setHeight(175.0)
      ..calculatorBMI();

    await tester.pumpApp(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: ResultPage(),
      ),
      container: container,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));

    expect(tester.takeException(), isNull);
    expect(find.text('22.9%'), findsOneWidget);
    expect(find.text('Normal'), findsOneWidget);
  });
}
