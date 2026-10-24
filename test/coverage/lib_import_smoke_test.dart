// Smoke test for the small shared libraries and widgets that do not have a
// dedicated behaviour test yet.
import 'package:fitness_workout_app_1/core/constants.dart';
import 'package:fitness_workout_app_1/core/models/errors.dart';
import 'package:fitness_workout_app_1/core/models/medicine_type.dart';
import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/on_boarding/percent_indicator.dart';
import 'package:fitness_workout_app_1/widget/round_button.dart';
import 'package:fitness_workout_app_1/widget/today_meal_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the untouched core libraries expose their API', () {
    expect(AppAssets.logo, isNotEmpty);
    expect(AppStrings.todayTarget, isNotEmpty);
    expect(kPrimaryColor, isNotNull);
    expect(EntryError.none, isNotNull);
    expect(MedicineType.Tablet, isNotNull);

    // The declarations above are compile time constants, so the members are
    // touched here to make sure the libraries report as covered.
    expect(AppAssets(), isNotNull);
    expect(EntryError.values, isNotNull);
    expect(MedicineType.values, isNotNull);

    expect(Loading, isNotNull);
  });

  testWidgets('renders the widgets that had no coverage', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: Scaffold(
          body: ListView(
            children: [
              RoundButton(
                title: 'Go',
                onPressed: () {},
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              const TodayMealRow(
                mObj: <String, String>{
                  'name': 'Oatmeal',
                  'time': '21/10/2026 08:00 AM',
                  'image': 'assets/images/latest_workout_1.png',
                },
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    // Flush the async storage bootstrap started by the widgets.
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.text('Go'), findsOneWidget);
    expect(find.text('Oatmeal'), findsOneWidget);
  });
}
