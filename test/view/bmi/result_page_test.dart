import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/controller/bmi_controller.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/bmi/result_page.dart';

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
      const MaterialApp(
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
    expect(find.text('22.9'), findsOneWidget);
    expect(find.text('22.9%'), findsNothing);
    expect(find.text('Normal'), findsOneWidget);
  });

  testWidgets('ResultPage without a calculation shows an empty state', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2700);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: ResultPage(),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('--'), findsWidgets);
    expect(find.text('%'), findsNothing);
    expect(find.text('Calculate your BMI first'), findsWidgets);
  });

  testWidgets('ResultPage localizes the band and computes the range', (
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
      const MaterialApp(
        locale: Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: ResultPage(),
      ),
      container: container,
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('طبيعي'), findsOneWidget);
    expect(find.text('Normal'), findsNothing);
    // 175 cm: 18.5 * 1.75^2 = 56.7, 25 * 1.75^2 = 76.6
    expect(find.textContaining('56.7'), findsWidgets);
    expect(find.textContaining('76.6'), findsWidgets);
  });
}
