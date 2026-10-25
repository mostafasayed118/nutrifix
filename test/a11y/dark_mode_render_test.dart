import 'package:fitness_workout_app_1/core/settings/locale_controller.dart';
import 'package:fitness_workout_app_1/core/settings/theme_controller.dart';
import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/profile/profile_view.dart';
import 'package:fitness_workout_app_1/view/water_tracker/water_tracker_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  setUp(() {
    ThemeController.resetForTest();
    AppColor.isDark = false;
    Get.reset();
  });

  tearDown(() {
    ThemeController.resetForTest();
    AppColor.isDark = false;
    Get.reset();
  });

  testWidgets('renders the dark background when the palette is dark',
      (tester) async {
    AppColor.isDark = true;

    await tester.pumpWidget(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: WaterTrackerView(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 10));

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.backgroundColor, const Color(0xff101014));
    expect(AppColor.backgroundColor, const Color(0xff101014));
    expect(AppColor.white, const Color(0xff1C1C22));
    expect(AppColor.black, const Color(0xfff2f2f4));
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('keeps the light background by default', (tester) async {
    await tester.pumpWidget(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: WaterTrackerView(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 10));

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.backgroundColor, const Color(0xffF5F5F5));
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('the profile dark mode switch flips the palette', (tester) async {
    Get.put(LocaleController());
    final theme = Get.put(ThemeController());

    await tester.pumpWidget(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: ProfileView(),
      ),
    );
    await tester.pump();

    expect(find.text('Dark Mode'), findsOneWidget);

    await tester.ensureVisible(find.text('Dark Mode'));
    await tester.pump();
    await tester.tap(find.byType(Switch));
    await tester.pump();

    expect(theme.isDark.value, isTrue);
    expect(AppColor.isDark, isTrue);
    await tester.pump(const Duration(seconds: 4));
  });
}
