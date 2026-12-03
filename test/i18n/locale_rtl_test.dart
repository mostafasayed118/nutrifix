import 'package:nutrifix/core/settings/locale_controller.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import '../support/pump_app.dart';

void main() {
  testWidgets('Arabic locale resolves to RTL', (tester) async {
    await tester.pumpApp(
      GetMaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Builder(
            builder: (context) => Text(Directionality.of(context).name),
          ),
        ),
      ),
    );

    expect(find.text('rtl'), findsOneWidget);
  });

  testWidgets('setLocale updates the observed locale', (tester) async {
    Get.put(LocaleController());
    addTearDown(Get.reset);

    await tester.pumpApp(
      const GetMaterialApp(
        supportedLocales: [Locale('en'), Locale('ar')],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: SizedBox.shrink()),
      ),
    );

    // runAsync: Get.updateLocale forces a full reassemble and waits for the
    // next frame, which never arrives while the fake clock is in control.
    await tester.runAsync(
      () => LocaleController.to.setLocale(const Locale('ar')),
    );

    expect(LocaleController.to.locale.value, const Locale('ar'));
  });
}
