import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/auth/local_auth.dart';
import 'package:nutrifix/core/data/repositories/authentication_repository.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/forget_password/password_forget_page_one.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/river_calories/features/views/nutrition_view.dart';
import 'package:nutrifix/view/home/finished_workout_view.dart';
import 'package:nutrifix/view/login_and_register/login_view.dart';
import 'package:nutrifix/view/photo_progress/comparison_view.dart';
import 'package:nutrifix/view/photo_progress/photo_progress_view.dart';
import 'package:nutrifix/view/photo_progress/progress_photo_repository.dart';
import 'package:nutrifix/view/photo_progress/providers/progress_photo_provider.dart';
import 'package:nutrifix/view/profile/achievements_view.dart';
import 'package:nutrifix/view/reminder/medicine_details/extended_section.dart';
import 'package:nutrifix/view/sleep_tracker/learn_more.dart';
import 'package:nutrifix/view/water_tracker/water_tracker_view.dart';
import 'package:nutrifix/view/workout_tracker/providers/workout_schedule_provider.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_repository.dart';
import 'package:nutrifix/widget/normal_button.dart';
import 'package:nutrifix/widget/react_button.dart';

import '../support/pump_app.dart';
import '../support/temp_storage.dart';

class _ThrowingPhotoRepository extends ProgressPhotoRepository {
  @override
  Future<void> load() async => throw StateError('disk full');
}

class _ThrowingWorkoutRepository extends WorkoutScheduleRepository {
  @override
  Future<void> load() async => throw StateError('disk full');
}

class _OkAuthRepository extends AuthenticationRepository {
  @override
  Future<void> sendPasswordResetEmail(String email) async {}
}

Widget _app(Widget home) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: home,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => Directory.systemTemp.path,
    );
    await initIsolatedAppStorage('full_check_regressions');
  });

  setUp(() async {
    await AppStorage().erase();
    PasswordForgetEmailPage.repositoryFactory = null;
    LocalAuth.enabled = false;
  });

  tearDown(() {
    PasswordForgetEmailPage.repositoryFactory = null;
    LocalAuth.enabled = false;
  });

  testWidgets('ExtendedSection renders without a medicine', (tester) async {
    await tester.pumpApp(_app(const Scaffold(body: ExtendedSection())));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(ListView), findsOneWidget);
  });

  testWidgets('MyReactButton renders its icon in a narrow parent',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      _app(
        Scaffold(
          body: Center(
            child: SizedBox(
              width: 280,
              child: MyReactButton(
                onPress: () {},
                btnName: 'Continue',
                icon: Icons.arrow_forward,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
  });

  testWidgets('NormalButton clamps its width to the available space',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      _app(
        Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 300,
              child: NormalButton(
                textColor: Colors.white,
                text: 'Continue',
                onPressed: () {},
                backgroundColor: Colors.green,
                widthSize: 330,
                heightSize: 50,
                borderColor: Colors.green,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(NormalButton)).width,
      lessThanOrEqualTo(300),
    );
  });

  testWidgets('FinishedWorkoutView fits a short screen', (tester) async {
    tester.view.physicalSize = const Size(390, 480);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(_app(const FinishedWorkoutView()));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(NormalButton), findsOneWidget);
  });

  testWidgets('LearnMore back button pops instead of pushing', (tester) async {
    await tester.pumpApp(
      _app(
        Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const LearnMoreSleep(),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(LearnMoreSleep), findsOneWidget);

    await tester.tap(find.byType(InkWell).first);
    await tester.pumpAndSettle();

    expect(find.text('open'), findsOneWidget);
    expect(find.byType(LearnMoreSleep), findsNothing);
  });

  testWidgets('NutritionView scrolls and labels the save action',
      (tester) async {
    await tester.pumpApp(_app(const NutritionViewNew()));
    await tester.pump();

    final scroll = tester.widget<SingleChildScrollView>(
      find.byType(SingleChildScrollView).first,
    );
    expect(scroll.physics, isNot(isA<NeverScrollableScrollPhysics>()));

    final button = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.save),
    );
    expect(button.tooltip, 'Save');
  });

  testWidgets('PhotoProgressView shows an error state when loading fails',
      (tester) async {
    await tester.pumpApp(
      _app(const PhotoProgressView()),
      overrides: [
        progressPhotoProvider.overrideWithValue(_ThrowingPhotoRepository()),
      ],
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('something went wrong'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('ComparisonView shows an error state when loading fails',
      (tester) async {
    await tester.pumpApp(
      _app(const ComparisonView()),
      overrides: [
        progressPhotoProvider.overrideWithValue(_ThrowingPhotoRepository()),
      ],
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('something went wrong'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('AchievementsView shows an error state when loading fails',
      (tester) async {
    await tester.pumpApp(
      _app(const AchievementsView()),
      overrides: [
        workoutScheduleProvider.overrideWithValue(_ThrowingWorkoutRepository()),
      ],
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('something went wrong'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('WaterTrackerView renders the liters unit in Arabic',
      (tester) async {
    await tester.pumpApp(
      keyedApp(home: const WaterTrackerView(), locale: const Locale('ar')),
    );
    await tester.pump(const Duration(milliseconds: 10));

    expect(find.textContaining('لتر'), findsWidgets);
    expect(find.textContaining('Liters'), findsNothing);
  });

  testWidgets('forgot password pops back to the login underneath',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    PasswordForgetEmailPage.repositoryFactory = () => _OkAuthRepository();

    await tester.pumpApp(
      _app(
        Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PasswordForgetEmailPage(),
                  ),
                );
              },
              child: const Text('open-forgot'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open-forgot'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'user@example.com');
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(find.text('open-forgot'), findsOneWidget);
    expect(find.byType(LoginView), findsNothing);
  });
}
