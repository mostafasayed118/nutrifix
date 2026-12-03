import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/settings/locale_controller.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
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
    LocaleController.resetForTest();
    addTearDown(LocaleController.resetForTest);

    await tester.pumpApp(
      const GetMaterialApp(
        supportedLocales: [Locale('en'), Locale('ar')],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: SizedBox.shrink()),
      ),
    );

    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold)),
    );
    await container.read(localeProvider.notifier).setLocale(const Locale('ar'));

    expect(container.read(localeProvider), const Locale('ar'));
    expect(LocaleController.currentLanguageCode, 'ar');
  });
}
