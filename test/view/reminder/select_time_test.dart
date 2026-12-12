import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/reminder/new_entry/new_entry_controller.dart';
import 'package:nutrifix/view/reminder/new_entry/select_time.dart';

import '../../support/pump_app.dart';

void main() {
  testWidgets('cancelling the time picker keeps the previous selection', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: Scaffold(body: Center(child: SelectTime())),
      ),
      container: container,
    );
    await tester.pump();

    await tester.tap(find.text('Select Time'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.widgetWithText(TextButton, 'Cancel'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.text('Select Time'), findsOneWidget);
    expect(container.read(newEntryProvider).selectedTimeOfDay, 'none');
  });
}
