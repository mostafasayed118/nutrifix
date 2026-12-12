// P28 follow-up: the seven sleep-alarm day chips must each measure at
// least 48x48dp at every width from 320dp up. Sizes are measured on the
// actual AnimatedContainer chips with tester.getSize. The order and tap
// tests are preservation pins: they pass on the old layout too and must
// keep passing after the redesign (same labels, same order, same toggle).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_add_alarm_view.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_alarm_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/pump_app.dart';

Future<void> _pumpAlarm(WidgetTester tester, Size surface) async {
  tester.view.physicalSize = surface;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.runAsync(SleepAlarmStore.instance.load);
  await tester.pumpApp(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: SleepAddAlarmView(date: DateTime(2026, 12, 9)),
    ),
  );
  await tester.pump();
}

Finder _chips() => find.byType(AnimatedContainer);

Color _chipColor(WidgetTester tester, Finder chip) {
  final container = tester.widget<AnimatedContainer>(chip);
  return (container.decoration as BoxDecoration).color!;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    SleepAlarmStore.instance.resetForTest();
  });
  tearDown(SleepAlarmStore.instance.resetForTest);

  for (final width in <double>[320, 390, 800, 1280]) {
    testWidgets(
        'every day chip measures at least 48x48 at width '
        '${width.toInt()}', (tester) async {
      await _pumpAlarm(tester, Size(width, 1000));

      final chips = _chips();
      expect(chips, findsNWidgets(7));
      for (var i = 0; i < 7; i++) {
        final size = tester.getSize(chips.at(i));
        debugPrint(
          'CHIP w${width.toInt()} day${i + 1}: '
          '${size.width.toStringAsFixed(1)}x${size.height.toStringAsFixed(1)}',
        );
        expect(
          size.width,
          greaterThanOrEqualTo(48),
          reason: 'chip ${i + 1} width ${size.width} < 48 at width $width',
        );
        expect(
          size.height,
          greaterThanOrEqualTo(48),
          reason: 'chip ${i + 1} height ${size.height} < 48 at width $width',
        );
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('all seven days present in order with the same labels', (
    tester,
  ) async {
    await _pumpAlarm(tester, const Size(800, 1600));

    final chips = _chips();
    expect(chips, findsNWidgets(7));
    final l10n = AppLocalizationsEn();
    final labels = <String?>[
      for (var i = 0; i < 7; i++)
        tester
            .widget<Text>(
              find
                  .descendant(
                    of: chips.at(i),
                    matching: find.byType(Text),
                  )
                  .first,
            )
            .data,
    ];
    expect(labels, <String?>[
      l10n.sleepDayMon,
      l10n.sleepDayTue,
      l10n.sleepDayWed,
      l10n.sleepDayThu,
      l10n.sleepDayFri,
      l10n.sleepDaySat,
      l10n.sleepDaySun,
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping a chip toggles its selected state and back', (
    tester,
  ) async {
    await _pumpAlarm(tester, const Size(800, 1600));

    final monChip = find.ancestor(
      of: find.text(AppLocalizationsEn().sleepDayMon),
      matching: find.byType(AnimatedContainer),
    );
    expect(monChip, findsOneWidget);
    final before = _chipColor(tester, monChip);

    await tester.tap(find.text(AppLocalizationsEn().sleepDayMon));
    await tester.pump(const Duration(milliseconds: 300));
    final afterTap = _chipColor(tester, monChip);
    expect(afterTap, isNot(before));

    await tester.tap(find.text(AppLocalizationsEn().sleepDayMon));
    await tester.pump(const Duration(milliseconds: 300));
    expect(_chipColor(tester, monChip), before);
    expect(tester.takeException(), isNull);
  });
}
