import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/core/settings/theme_controller.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/profile/profile_view.dart';
import 'package:nutrifix/view/water_tracker/water_tracker_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import '../support/pump_app.dart';

void main() {
  setUp(() {
    ThemeController.resetForTest();
    AppColor.isDark = false;
    Get.reset();
    registerAppDependencies();
  });

  tearDown(() {
    ThemeController.resetForTest();
    AppColor.isDark = false;
    Get.reset();
  });

  testWidgets('renders the dark background when the palette is dark',
      (tester) async {
    AppColor.isDark = true;

    await tester.pumpApp(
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
    await tester.pumpApp(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: WaterTrackerView(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 10));

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.backgroundColor, const Color(0xffFFF8F7));
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('the profile dark mode switch flips the palette', (tester) async {
    await tester.pumpApp(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: ProfileView(),
      ),
    );
    await tester.pump();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(ProfileView)),
    );

    expect(find.text('Dark Mode'), findsOneWidget);

    await tester.ensureVisible(find.text('Dark Mode'));
    await tester.pump();
    await tester.tap(find.byType(Switch));
    await tester.pump();

    expect(container.read(themeProvider).isDark, isTrue);
    expect(AppColor.isDark, isTrue);
    await tester.pump(const Duration(seconds: 4));
  });
}
