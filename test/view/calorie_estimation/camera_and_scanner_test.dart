import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/core/models/river_ai_model.dart';
import 'package:nutrifix/core/settings/ai_consent.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';
import 'package:nutrifix/river_calories/features/viewmodels/nutrition_controller.dart';
import 'package:nutrifix/river_calories/features/views/home_view.dart';
import 'package:nutrifix/river_calories/features/widgets/error_dialog.dart';
import 'package:nutrifix/river_calories/features/widgets/loader.dart';
import 'package:nutrifix/view/calorie_estimation/camera_nav.dart';
import 'package:nutrifix/view/main_tab/main_tab_view.dart';
import 'package:nutrifix/widget/ai_model_dropdown.dart';
import 'package:nutrifix/widget/normal_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/pump_app.dart';
import '../../support/temp_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final l10n = AppLocalizationsEn();
  const MethodChannel imagePickerChannel = MethodChannel(
    'plugins.flutter.io/image_picker',
  );

  setUpAll(() async {
    await initIsolatedAppStorage('camera_and_scanner');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage().erase();
    AiConsent.resetCache();

    // No real image picker: a cancelled pick returns null by default.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(imagePickerChannel, (call) async => null);

    // Pre-accept consent so no consent dialog intercepts the button taps.
    await AppStorage().write(AiConsent.storageKey, true);
    AiConsent.resetCache();
  });

  tearDown(() {
    AiConsent.resetCache();
    MainTabView.onExitOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(imagePickerChannel, null);
  });

  Future<ProviderContainer> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    registerAppDependencies();

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpApp(
      MaterialApp(
        navigatorKey: AppRoutes.rootNavigatorKey,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        onGenerateRoute: AppRoutes.routeFor,
        routes: AppRoutes.legacyRoutes,
        initialRoute: AppRoutes.mainTab,
      ),
      container: container,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    return container;
  }

  Future<void> pumpRoute(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  void expectScreenInTab(WidgetTester tester, Type type, int tabId) {
    final finder = find.byType(type);
    expect(finder, findsOneWidget, reason: '$type is not on screen');
    expect(
      Navigator.of(tester.element(finder)),
      same(AppRoutes.nestedKey(tabId)!.currentState),
      reason: '$type is not in tab $tabId',
    );
    expect(find.byType(BottomAppBar), findsOneWidget);
  }

  Future<void> tapCaloriesTab(WidgetTester tester) async {
    await tester.tap(
      find
          .descendant(
            of: find.byType(BottomAppBar),
            matching: find.bySemanticsLabel('Calories'),
          )
          .first,
    );
    await tester.pump();
  }

  Future<void> openScanner(WidgetTester tester) async {
    await tapCaloriesTab(tester);
    expect(find.byType(CameraNavView), findsOneWidget);

    await tester.tap(
      find.widgetWithText(NormalButton, AppStrings.caloriesEstimation),
    );
    await pumpRoute(tester);
    expectScreenInTab(tester, HomeViewNew, AppRoutes.caloriesTab);
  }

  testWidgets('Calories tab hub pushes the scanner into the Calories tab', (
    tester,
  ) async {
    await pumpApp(tester);
    await tapCaloriesTab(tester);

    final hubButtons = tester.widgetList<NormalButton>(
      find.descendant(
        of: find.byType(CameraNavView),
        matching: find.byType(NormalButton),
      ),
    );
    expect(
      hubButtons.map((button) => button.text).toList(),
      <String>['Progress Tracker', 'Calories Estimation'],
    );

    await openScanner(tester);
    // The tab root stays mounted in the IndexedStack while its nested
    // navigator holds the scanner on top of it.
    expect(find.byType(CameraNavView), findsOneWidget);
  });

  testWidgets('scanner exposes the four AI model options in order', (
    tester,
  ) async {
    await pumpApp(tester);
    await openScanner(tester);

    expect(
      find.byWidgetPredicate(
        (widget) => widget is DropdownButtonFormField<RiverAiModel>,
      ),
      findsOneWidget,
    );
    expect(find.byType(AiModelDropdown), findsOneWidget);

    // DropdownButtonFormField keeps its items in the builder closure; the
    // DropdownButton it builds exposes them for inspection.
    final buttonFinder = find.byWidgetPredicate(
      (widget) => widget is DropdownButton<RiverAiModel>,
    );
    expect(buttonFinder, findsOneWidget);
    final button = tester.widget<DropdownButton<RiverAiModel>>(buttonFinder);
    final labels =
        button.items!.map((item) => (item.child as Text).data).toList();
    expect(
      labels,
      <String>[
        'DeepSeek V4.1 Flash',
        'DeepSeek V4.1 Flash 1017',
        'GLM 5.3 Flash',
        'Nemotron 3.5 Super VL',
      ],
    );
    expect(
      labels,
      RiverAiModel.available.map((model) => model.label).toList(),
    );
  });

  testWidgets('scanner exposes Capture Image and Load from Gallery buttons', (
    tester,
  ) async {
    await pumpApp(tester);
    await openScanner(tester);

    expect(
      find.widgetWithText(NormalButton, l10n.aiCaloriesCaptureImage),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(NormalButton, l10n.aiCaloriesLoadGallery),
      findsOneWidget,
    );
    expect(find.widgetWithText(NormalButton, 'Capture Image'), findsOneWidget);
    expect(
      find.widgetWithText(NormalButton, 'Load from Gallery'),
      findsOneWidget,
    );
  });

  testWidgets('scanner loading state shows and hides the loader', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    await openScanner(tester);

    expect(find.byType(LoaderNew), findsNothing);
    final controller = container.read(nutritionProvider.notifier);
    controller.setLoading(true);
    await tester.pump();
    expect(find.byType(LoaderNew), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    controller.setLoading(false);
    await tester.pump();
    expect(find.byType(LoaderNew), findsNothing);
  });

  testWidgets('cancelled image capture shows the No image selected error', (
    tester,
  ) async {
    await pumpApp(tester);
    await openScanner(tester);

    await tester.tap(
      find.widgetWithText(NormalButton, l10n.aiCaloriesCaptureImage),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text(l10n.aiCaloriesNoImageSelected), findsOneWidget);
    expect(find.text(l10n.aiCaloriesAnalysisFailed), findsNothing);
    expect(find.byType(LoaderNew), findsNothing);

    // The snackbar runs a 4s dismiss timer and a 1s forward/reverse
    // animation. Let both finish so no ticker or pending timer leaks into the
    // next test.
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
  });

  testWidgets('image picker failure shows the analysis failed dialog', (
    tester,
  ) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(imagePickerChannel, (call) async {
      throw PlatformException(code: 'image_picker_failed');
    });

    await pumpApp(tester);
    await openScanner(tester);

    await tester.tap(
      find.widgetWithText(NormalButton, l10n.aiCaloriesLoadGallery),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(ErrorDialogNew), findsOneWidget);
    expect(find.text(l10n.aiCaloriesAnalysisFailed), findsOneWidget);
    expect(
      find.text('Could not analyze the image. Please try again.'),
      findsOneWidget,
    );
    expect(find.text(l10n.aiCaloriesNoImageSelected), findsNothing);
  });
}
