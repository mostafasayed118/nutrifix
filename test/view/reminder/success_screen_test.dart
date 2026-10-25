import 'package:fitness_workout_app_1/core/controller/medicine_controller.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/reminder/home_page_reminder.dart';
import 'package:fitness_workout_app_1/view/reminder/success_screen/success_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('success replaces itself with the reminder list', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    Get.reset();
    Get.put(MedicineController());

    await tester.pumpWidget(
      Sizer(
        builder: (context, orientation, deviceType) => const GetMaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: [Locale('en'), Locale('ar')],
          home: SuccessScreen(),
        ),
      ),
    );
    await tester.pump();

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(find.byType(HomePageReminder), findsOneWidget);
    expect(find.byType(SuccessScreen, skipOffstage: false), findsNothing);
  });
}
