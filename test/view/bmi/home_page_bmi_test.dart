import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/settings/local_profile.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/bmi/home_page_bmi.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/pump_app.dart';
import '../../support/temp_storage.dart';

Future<void> _pumpBmi(WidgetTester tester, {bool dark = false}) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpApp(
    MaterialApp(
      theme: ThemeData(
        brightness: dark ? Brightness.dark : Brightness.light,
        extensions: [dark ? AppColorTheme.dark : AppColorTheme.light],
      ),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: const HomePageBmi(),
    ),
  );
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedAppStorage('bmi_home');
  });

  setUp(() async {
    await AppStorage().erase();
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('renders the 100 cm height default in light and dark',
      (tester) async {
    await _pumpBmi(tester);
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey<String>('bmi-height-value')),
          )
          .data,
      '100',
    );

    await _pumpBmi(tester, dark: true);
    final heightValue = tester.widget<Text>(
      find.byKey(const ValueKey<String>('bmi-height-value')),
    );
    expect(heightValue.data, '100');
    expect(heightValue.data, isNot('54'));
    expect(heightValue.data, isNot('160'));
  });

  testWidgets('greets the stored profile name', (tester) async {
    await AppStorage().write(LocalProfile.storageKey, {'fullName': 'Sara'});

    await _pumpBmi(tester);

    expect(find.text('Sara'), findsOneWidget);
    expect(find.text('Mustafa'), findsNothing);
  });

  testWidgets('falls back to the generic welcome without a name',
      (tester) async {
    await _pumpBmi(tester);

    final l10n = AppLocalizations.of(
      tester.element(find.byType(HomePageBmi)),
    );
    expect(find.text(l10n.bmiWelcome), findsOneWidget);
    expect(find.text('Mustafa'), findsNothing);
  });
}
