// Behaviour tests for the screens that the coverage report flagged as
// (almost) untested.
import 'dart:io';

import 'package:fitness_workout_app_1/app/composition/app_dependencies.dart';
import 'package:fitness_workout_app_1/core/settings/local_profile.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/bmi/home_page_bmi.dart';
import 'package:fitness_workout_app_1/view/login_and_register/complete_profile_view.dart';
import 'package:fitness_workout_app_1/view/main_tab/select_view.dart';
import 'package:fitness_workout_app_1/view/meal_planner/meal_food_details_view.dart';
import 'package:fitness_workout_app_1/view/photo_progress/comparison_view.dart';
import 'package:fitness_workout_app_1/view/photo_progress/models/progress_photo.dart';
import 'package:fitness_workout_app_1/view/workout_tracker/add_schedule_view.dart';
import 'package:fitness_workout_app_1/view/workout_tracker/exercises_step_details.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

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
    await initIsolatedGetStorage('uncovered_screens');
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_pathProviderChannel, null);
  });

  setUp(() async {
    Get.reset();
    registerAppDependencies();
    await GetStorage().erase();
  });

  group('screens without behaviour coverage', () {
    testWidgets('comparison view renders the two compared photos', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));

      await tester.pumpWidget(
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

      await tester.pumpWidget(_app(const CompleteProfileView()));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text(AppStrings.completeProfileTitle), findsOneWidget);
      expect(find.text(AppStrings.completeProfileSubTitle), findsOneWidget);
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

      await tester.pumpWidget(_app(const CompleteProfileView()));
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

      await tester.pumpWidget(
        _app(
          const MealFoodDetailsView(
            eObj: <String, String>{'name': 'Oatmeal'},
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

      await tester.pumpWidget(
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

      await tester.pumpWidget(
        _app(
          const ExercisesStepDetails(
            eObj: <String, String>{'title': 'Leg day'},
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

      await tester.pumpWidget(_app(const SelectView()));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text(AppStrings.workoutTracker), findsOneWidget);
      expect(find.text(AppStrings.mealPlanner), findsOneWidget);
      expect(find.text(AppStrings.sleepTracker), findsOneWidget);
    });

    testWidgets('bmi page renders the calculator', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_app(const HomePageBmi()));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text(AppStrings.titleBmi), findsOneWidget);
      expect(find.text(AppStrings.calculate), findsOneWidget);
    });
  });
}
