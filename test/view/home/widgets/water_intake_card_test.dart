import 'package:nutrifix/core/controller/water_controller.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/home/widgets/water_intake_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../support/temp_storage.dart';
import '../../../support/pump_app.dart';

void main() {
  setUpAll(() async {
    await initIsolatedGetStorage('water_intake_card');
  });

  setUp(() async {
    await GetStorage().erase();
  });

  tearDown(() async {
    await GetStorage().erase();
  });

  late TextEditingController textController;

  Future<WaterController> pumpCard(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    textController = TextEditingController();
    addTearDown(textController.dispose);

    await tester.pumpApp(
      GetMaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: Scaffold(
          body: Row(
            children: [
              Expanded(
                child: WaterIntakeCard(
                  textController: textController,
                  width: 800,
                ),
              ),
              const SizedBox(width: 40),
              const Expanded(child: SizedBox()),
            ],
          ),
        ),
      ),
      container: container,
    );
    await tester.pump();
    return container.read(waterProvider.notifier);
  }

  // The add button shows a Get snackbar for two seconds; let its timer fire so
  // the test does not end with a pending timer.
  Future<void> drainSnackbar(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
  }

  testWidgets('adds the entered millilitres and clears the field', (
    tester,
  ) async {
    final waterController = await pumpCard(tester);

    await tester.enterText(find.byType(TextField), '250');
    await tester.tap(find.byTooltip(AppStrings.addWaterIntake));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(waterController.totalMl, 250);
    expect(textController.text, isEmpty);

    await drainSnackbar(tester);
  });

  testWidgets('zero input adds the glass default', (tester) async {
    final waterController = await pumpCard(tester);

    await tester.enterText(find.byType(TextField), '0');
    await tester.tap(find.byTooltip(AppStrings.addWaterIntake));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(waterController.totalMl, WaterController.glassMl);
    expect(textController.text, isEmpty);

    await drainSnackbar(tester);
  });

  testWidgets('unparsable input adds the glass default', (tester) async {
    final waterController = await pumpCard(tester);

    await tester.enterText(find.byType(TextField), 'abc');
    await tester.tap(find.byTooltip(AppStrings.addWaterIntake));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(waterController.totalMl, WaterController.glassMl);
    expect(textController.text, isEmpty);

    await drainSnackbar(tester);
  });
}
