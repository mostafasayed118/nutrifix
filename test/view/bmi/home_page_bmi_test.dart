import 'package:fitness_workout_app_1/app/composition/app_dependencies.dart';
import 'package:fitness_workout_app_1/core/settings/local_profile.dart';
import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/bmi/home_page_bmi.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/temp_storage.dart';

Future<void> _pumpBmi(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    const GetMaterialApp(
      locale: Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: [Locale('en'), Locale('ar')],
      home: HomePageBmi(),
    ),
  );
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedGetStorage('bmi_home');
  });

  setUp(() async {
    await GetStorage().erase();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    Get.reset();
    registerAppDependencies();
  });

  testWidgets('renders the 100 cm height default in light and dark',
      (tester) async {
    addTearDown(() => AppColor.isDark = false);

    await _pumpBmi(tester);
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey<String>('bmi-height-value')),
          )
          .data,
      '100',
    );

    AppColor.isDark = true;
    await _pumpBmi(tester);
    final heightValue = tester.widget<Text>(
      find.byKey(const ValueKey<String>('bmi-height-value')),
    );
    expect(heightValue.data, '100');
    expect(heightValue.data, isNot('54'));
    expect(heightValue.data, isNot('160'));
  });

  testWidgets('greets the stored profile name', (tester) async {
    await GetStorage().write(LocalProfile.storageKey, {'fullName': 'Sara'});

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
