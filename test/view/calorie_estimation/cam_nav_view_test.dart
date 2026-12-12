import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/calorie_estimation/camera_nav.dart';

import '../../support/pump_app.dart';

Future<void> _pumpAt(
  WidgetTester tester, {
  required Size size,
  required Locale locale,
  bool dark = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpApp(
    MaterialApp(
      theme: ThemeData(
        brightness: dark ? Brightness.dark : Brightness.light,
        extensions: [dark ? AppColorTheme.dark : AppColorTheme.light],
      ),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const <Locale>[Locale('en'), Locale('ar')],
      home: const CameraNavView(),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('renders the Choose a Feature title and both buttons',
      (tester) async {
    await _pumpAt(
      tester,
      size: const Size(390, 844),
      locale: const Locale('en'),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Choose a Feature'), findsOneWidget);
    expect(find.text('Select Page'), findsNothing);
    expect(find.text('Progress Tracker'), findsOneWidget);
    expect(find.text('Calories Estimation'), findsOneWidget);
  });

  for (final entry in <MapEntry<String, Size>>[
    const MapEntry<String, Size>('compact', Size(390, 844)),
    const MapEntry<String, Size>('expanded', Size(1280, 800)),
  ]) {
    for (final dark in <bool>[false, true]) {
      testWidgets(
          'renders without overflow at ${entry.key} '
          '${dark ? 'dark' : 'light'}', (tester) async {
        await _pumpAt(
          tester,
          size: entry.value,
          locale: const Locale('en'),
          dark: dark,
        );

        expect(tester.takeException(), isNull);
        expect(find.text('Choose a Feature'), findsOneWidget);
        expect(find.text('Progress Tracker'), findsOneWidget);
        expect(find.text('Calories Estimation'), findsOneWidget);
      });
    }
  }

  testWidgets('Arabic locale renders the localized title', (tester) async {
    await _pumpAt(
      tester,
      size: const Size(390, 844),
      locale: const Locale('ar'),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('اختر ميزة'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(CameraNavView))),
      TextDirection.rtl,
    );
  });
}
