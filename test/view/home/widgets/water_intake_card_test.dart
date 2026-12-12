import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/controller/water_controller.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';
import 'package:nutrifix/view/home/widgets/water_intake_card.dart';
import 'package:simple_animation_progress_bar/simple_animation_progress_bar.dart';

import '../../../support/pump_app.dart';
import '../../../support/temp_storage.dart';

void main() {
  setUpAll(() async {
    await initIsolatedAppStorage('water_intake_card');
  });

  setUp(() async {
    await AppStorage().erase();
  });

  tearDown(() async {
    await AppStorage().erase();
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
      MaterialApp(
        navigatorKey: AppRoutes.rootNavigatorKey,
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
    await tester.tap(find.byTooltip(AppLocalizationsEn().addWaterIntake));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(waterController.totalMl, 250);
    expect(textController.text, isEmpty);

    await drainSnackbar(tester);
  });

  testWidgets('the progress bar follows the recorded intake', (
    tester,
  ) async {
    final waterController = await pumpCard(tester);

    await tester.enterText(find.byType(TextField), '250');
    await tester.tap(find.byTooltip(AppLocalizationsEn().addWaterIntake));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(waterController.progress, 0.125);
    final bar = tester.widget<SimpleAnimationProgressBar>(
      find.byType(SimpleAnimationProgressBar),
    );
    expect(bar.ratio, 0.125);

    await drainSnackbar(tester);
  });

  testWidgets('zero input adds the glass default', (tester) async {
    final waterController = await pumpCard(tester);

    await tester.enterText(find.byType(TextField), '0');
    await tester.tap(find.byTooltip(AppLocalizationsEn().addWaterIntake));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(waterController.totalMl, WaterController.glassMl);
    expect(textController.text, isEmpty);

    await drainSnackbar(tester);
  });

  testWidgets('unparsable input adds the glass default', (tester) async {
    final waterController = await pumpCard(tester);

    await tester.enterText(find.byType(TextField), 'abc');
    await tester.tap(find.byTooltip(AppLocalizationsEn().addWaterIntake));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(waterController.totalMl, WaterController.glassMl);
    expect(textController.text, isEmpty);

    await drainSnackbar(tester);
  });
}
