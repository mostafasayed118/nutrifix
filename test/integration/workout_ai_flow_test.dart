import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/services/river_ai_service.dart';
import 'package:nutrifix/core/settings/ai_consent.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/ui/saved_requests_page.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';
import 'package:nutrifix/river_workout/features/models/workout_plan_model.dart';
import 'package:nutrifix/river_workout/features/viewmodels/workout_plan_viewmodel.dart';
import 'package:nutrifix/river_workout/features/views/workout_plan_form.dart';
import 'package:nutrifix/river_workout/features/views/workout_plan_result.dart';
import 'package:nutrifix/widget/custom_input_field.dart';

import '../support/pump_app.dart';
import '../support/temp_storage.dart';

const String _aiResponse =
    'Title: Full body starter\nDescription: 3 sets of squats.';
const String _planTitle = 'Full body starter';
const String _planDescription = '3 sets of squats.';

/// Answers the generation call without touching the network.
class _FakeRiverAiService extends RiverAiService {
  _FakeRiverAiService(this.response);

  final String response;
  int calls = 0;

  @override
  Future<String> generateText(
    String prompt, {
    String? model,
    int maxTokens = 16384,
    String? reasoningEffort,
  }) async {
    calls++;
    return response;
  }
}

Widget _host(Widget home) {
  return MaterialApp(
    navigatorKey: AppRoutes.rootNavigatorKey,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    onGenerateRoute: AppRoutes.routeFor,
    home: home,
  );
}

Widget _savedWorkoutPage({Key? key}) {
  return SavedRequestsPage<WorkoutPlan>(
    key: key,
    controllerOf: (ref) => ref.read(workoutPlanProvider.notifier),
    emptyMessage: (l10n) => l10n.aiNoSavedWorkoutPlans,
    fieldsOf: (plan) => (
      title: plan.title,
      subtitle: plan.subtitle,
      description: plan.description,
    ),
  );
}

ProviderContainer _container(RiverAiService service) {
  final container = ProviderContainer(
    overrides: [riverAiServiceProvider.overrideWithValue(service)],
  );
  addTearDown(container.dispose);
  return container;
}

/// The nine inputs `WorkoutPlanForm` validates, in the order it builds them.
const List<String> _inputValues = <String>[
  '30', // Age
  '180', // Height
  '75', // Weight
  'Build muscle', // Goal
  'Intermediate', // Fitness Level
  '4', // Days
  '1', // Hours
  'None', // Health Condition
  'Full body', // Routine
];

Future<void> _fillEveryInput(WidgetTester tester) async {
  final fields = find.byType(CustomInputField);
  expect(fields, findsNWidgets(_inputValues.length));
  for (var index = 0; index < _inputValues.length; index++) {
    await tester.enterText(
      find.descendant(
          of: fields.at(index), matching: find.byType(TextFormField)),
      _inputValues[index],
    );
  }
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final l10n = AppLocalizationsEn();

  setUpAll(() async {
    await initIsolatedAppStorage('workout_ai_flow');
  });

  setUp(() async {
    await AppStorage().erase();
    AiConsent.resetCache();
    WorkoutPlanViewModel.writeOverride = null;
  });

  tearDown(() {
    WorkoutPlanViewModel.writeOverride = null;
  });

  testWidgets(
      'form submit renders the result, saving persists the plan and the saved '
      'page renders it from storage', (tester) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    // Consent is pre-accepted, so the form must not open the consent dialog.
    await AppStorage().write(AiConsent.storageKey, true);
    AiConsent.resetCache();

    final service = _FakeRiverAiService(_aiResponse);
    final container = _container(service);

    await tester.pumpApp(_host(const WorkoutPlanForm()), container: container);
    await tester.pump();
    expect(find.byType(WorkoutPlanForm), findsOneWidget);

    await _fillEveryInput(tester);

    final generateButton =
        find.widgetWithText(MaterialButton, l10n.aiWorkoutGenerateButton);
    expect(generateButton, findsOneWidget);
    await tester.tap(generateButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 400));

    expect(service.calls, 1);
    expect(find.byType(WorkoutPlanResult), findsOneWidget);
    expect(find.text(_planTitle), findsOneWidget);

    // The generated plan landed in the provider the form used.
    final viewModel = container.read(workoutPlanProvider.notifier);
    expect(container.read(workoutPlanProvider).plan?.title, _planTitle);
    expect(viewModel.getSavedWorkoutPlans(), isEmpty);

    final saveButton = find.widgetWithText(MaterialButton, l10n.save);
    expect(saveButton, findsOneWidget);
    await tester.tap(saveButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final saved = viewModel.getSavedWorkoutPlans();
    expect(saved, hasLength(1));
    expect(saved.single.title, _planTitle);
    expect(saved.single.description, _planDescription);

    final stored = AppStorage().read(WorkoutPlanViewModel.storageKey);
    expect(stored, isNotNull);
    expect(stored, isA<List<dynamic>>());
    final storedEntries = stored as List<dynamic>;
    expect(storedEntries, hasLength(1));
    expect(storedEntries.single, containsPair('title', _planTitle));
    expect(storedEntries.single, containsPair('description', _planDescription));

    // Drain the save SnackBar timer so the test ends with no pending timer.
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 500));

    // Drop the whole flow, then read the plan through a brand-new container so
    // the saved page can only render what storage actually holds.
    await tester.pumpApp(const SizedBox.shrink());
    await tester.pump();
    final reloadedContainer = _container(_FakeRiverAiService(_aiResponse));
    final reloaded = reloadedContainer.read(workoutPlanProvider.notifier);
    expect(reloadedContainer.read(workoutPlanProvider).plan, isNull);
    expect(reloaded.getSavedWorkoutPlans(), hasLength(1));

    // Phone width: the saved page keeps the single-pane list + dialog.
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      _host(_savedWorkoutPage()),
      container: reloadedContainer,
    );
    await tester.pump();

    expect(find.byType(SavedRequestsPage<WorkoutPlan>), findsOneWidget);
    expect(find.byType(ListTile), findsOneWidget);
    expect(find.text(_planTitle), findsOneWidget);
    expect(find.text(AppStrings.aiWorkoutGeneratedSubtitle), findsOneWidget);
  });

  testWidgets('saved workouts page becomes a two-pane list-detail when wide',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = _container(_FakeRiverAiService(_aiResponse));
    final viewModel = container.read(workoutPlanProvider.notifier);

    // The save path shows a snackbar, so the app must exist before saving.
    await tester.pumpApp(
      _host(_savedWorkoutPage()),
      container: container,
    );
    await tester.pump();
    await viewModel.generateWorkoutPlan(const {'Age': '30'});
    await viewModel.saveWorkoutPlan();

    // A fresh page instance reads the freshly saved list.
    await tester.pumpApp(
      _host(_savedWorkoutPage(key: UniqueKey())),
      container: container,
    );
    await tester.pump();

    // The list and the detail pane render side by side: the plan text appears
    // once in the tile and once in the detail, separated by the divider.
    expect(find.byType(SavedRequestsPage<WorkoutPlan>), findsOneWidget);
    expect(find.byType(VerticalDivider), findsOneWidget);
    expect(find.text(_planTitle), findsNWidgets(2));

    // Leave storage empty for the next test: AppStorage flushes queue behind
    // the future, so the last write must be the removal.
    await viewModel.deleteWorkoutPlan(0);
    // Let the save/delete snackbar timers expire before the tree goes away.
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('saved workout page shows the empty state when storage is empty',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = _container(_FakeRiverAiService(_aiResponse));

    await tester.pumpApp(
      _host(_savedWorkoutPage()),
      container: container,
    );
    await tester.pump();

    expect(find.byType(SavedRequestsPage<WorkoutPlan>), findsOneWidget);
    expect(find.text(l10n.aiNoSavedWorkoutPlans), findsOneWidget);
    expect(find.byType(ListTile), findsNothing);
  });
}
