// Behaviour tests for the screens that the coverage report flagged as
// (almost) untested.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/settings/local_profile.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';
import 'package:nutrifix/view/bmi/home_page_bmi.dart';
import 'package:nutrifix/view/login_and_register/complete_profile_view.dart';
import 'package:nutrifix/view/main_tab/select_view.dart';
import 'package:nutrifix/view/meal_planner/meal_food_details_view.dart';
import 'package:nutrifix/view/meal_planner/models/meal_catalog_item.dart';
import 'package:nutrifix/view/photo_progress/comparison_view.dart';
import 'package:nutrifix/view/photo_progress/models/progress_photo.dart';
import 'package:nutrifix/view/workout_tracker/add_schedule_view.dart';
import 'package:nutrifix/view/workout_tracker/exercises_step_details.dart';
import 'package:nutrifix/view/workout_tracker/models/exercise_step_details_data.dart';
import 'package:nutrifix/widget/step_detail_row.dart';

import '../support/pump_app.dart';
import '../support/temp_storage.dart';

const MethodChannel _pathProviderChannel = MethodChannel(
  'plugins.flutter.io/path_provider',
);

Widget _app(Widget child) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: child,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      _pathProviderChannel,
      (call) async => Directory.systemTemp.path,
    );
    await initIsolatedAppStorage('uncovered_screens');
  });

  setUp(() async {
    await AppStorage().erase();
  });

  group('screens without behaviour coverage', () {
    testWidgets('comparison view renders the two compared photos', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));

      await tester.pumpApp(
        _app(
          ComparisonView(
            before: ProgressPhoto(
              id: 1,
              path: 'missing-before.png',
              date: DateTime(2026, 10, 1),
            ),
            after: ProgressPhoto(
              id: 2,
              path: 'missing-after.png',
              date: DateTime(2026, 10, 21),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text(l10n.photoProgressYourProgress), findsOneWidget);
      expect(find.text(l10n.photoProgressBefore), findsOneWidget);
      expect(find.text(l10n.photoProgressAfter), findsOneWidget);
    });

    testWidgets('complete profile view renders the profile form', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpApp(_app(const CompleteProfileView()));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(
          find.text(AppLocalizationsEn().completeProfileTitle), findsOneWidget);
      expect(find.text(AppLocalizationsEn().completeProfileSubTitle),
          findsOneWidget);
    });

    testWidgets('complete profile view prefills the stored profile', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await LocalProfile.merge({
        'dateOfBirth': '1996-04-12',
        'height': '170',
        'weight': '72',
        'gender': 'Female',
      });

      await tester.pumpApp(_app(const CompleteProfileView()));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('1996-04-12'), findsOneWidget);
      expect(find.text('170'), findsOneWidget);
      expect(find.text('72'), findsOneWidget);
      expect(find.text('Female'), findsWidgets);
    });

    testWidgets('meal food details view renders the selected meal', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpApp(
        _app(
          const MealFoodDetailsView(
            eObj: MealCatalogItem(name: 'Oatmeal'),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Oatmeal'), findsOneWidget);
    });

    testWidgets('add schedule view renders the schedule form', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));

      await tester.pumpApp(
        _app(AddScheduleView(date: DateTime(2026, 10, 21))),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text(l10n.workoutAddSchedule), findsOneWidget);
      expect(find.text(l10n.workoutTitleField), findsWidgets);
    });

    testWidgets('exercise step details renders the exercise steps', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));

      await tester.pumpApp(
        _app(
          ExercisesStepDetails(
            eObj: WorkoutStepDetailsData(
              title: 'Leg day',
              steps: [
                ExerciseStep(
                  number: '01',
                  title: l10n.workoutStepSpreadArmsTitle,
                  detail: l10n.workoutStepSpreadArmsDetail,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Leg day'), findsOneWidget);
      expect(find.text(l10n.workoutStepSpreadArmsTitle), findsOneWidget);
    });

    testWidgets('select view lists every destination', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpApp(_app(const SelectView()));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text(AppLocalizationsEn().workoutTracker), findsOneWidget);
      expect(find.text(AppLocalizationsEn().mealPlanner), findsOneWidget);
      expect(find.text(AppLocalizationsEn().sleepTracker), findsOneWidget);
    });

    testWidgets('bmi page renders the calculator', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpApp(_app(const HomePageBmi()));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text(AppLocalizationsEn().titleBmi), findsOneWidget);
      expect(find.text(AppLocalizationsEn().calculate), findsOneWidget);
    });
  });
}
