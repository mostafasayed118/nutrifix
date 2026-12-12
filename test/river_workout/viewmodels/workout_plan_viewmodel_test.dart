import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/services/river_ai_service.dart';
import 'package:nutrifix/core/settings/locale_controller.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';
import 'package:nutrifix/river_workout/features/models/workout_plan_model.dart';
import 'package:nutrifix/river_workout/features/viewmodels/workout_plan_viewmodel.dart';

import '../../support/fake_river.dart';
import '../../support/pump_app.dart';
import '../../support/temp_storage.dart';

/// A [RiverAiService] whose reply is completed by the test, so the view-model
/// can be logged out while the request is still in flight.
class _PendingRiverAiService extends RiverAiService {
  _PendingRiverAiService(this.reply);

  final Completer<String> reply;

  @override
  Future<String> generateText(
    String prompt, {
    String? model,
    int maxTokens = 16384,
    String? reasoningEffort,
  }) {
    return reply.future;
  }
}

ProviderContainer _container(RiverAiService service) {
  final container = ProviderContainer(
    overrides: [riverAiServiceProvider.overrideWithValue(service)],
  );
  addTearDown(container.dispose);
  return container;
}

WorkoutPlanViewModel _viewModel(ProviderContainer container) =>
    container.read(workoutPlanProvider.notifier);

WorkoutPlanState _state(ProviderContainer container) =>
    container.read(workoutPlanProvider);

/// Snackbars need a live `MaterialApp` host, so the save/delete cases pump a
/// bare host and reuse the container it was given.
Future<ProviderContainer> _pumpHost(
  WidgetTester tester, {
  RiverAiService? service,
}) async {
  final container = ProviderContainer(
    overrides: [
      if (service != null) riverAiServiceProvider.overrideWithValue(service),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpApp(
    const MaterialApp(home: Scaffold(body: SizedBox())),
    container: container,
  );
  await tester.pump();
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedAppStorage('workout_plan_viewmodel');
  });

  setUp(() async {
    WorkoutPlanViewModel.writeOverride = null;
    LocaleController.resetForTest();
    await AppStorage().erase();
  });

  tearDown(() {
    WorkoutPlanViewModel.writeOverride = null;
  });

  test('buildWorkoutPlanPrompt carries the task, fields, format and language',
      () {
    const inputs = <String, String>{
      'Age': '30',
      'Height': '180',
      'Goal': 'build muscle',
      'Days': '4',
    };

    final prompt = buildWorkoutPlanPrompt(inputs, languageCode: 'ar');

    expect(prompt, contains('workout plan'));
    for (final entry in inputs.entries) {
      expect(prompt, contains('${entry.key}: ${entry.value}'));
    }
    expect(prompt, contains('Title:'));
    expect(prompt, contains('Description:'));
    expect(prompt, contains('Arabic'));
    expect(prompt, contains('ar'));
  });

  testWidgets('generateWorkoutPlan parses the reply and clears loading',
      (tester) async {
    final container = await _pumpHost(
      tester,
      service: riverReturning('# Push\n**3x10** bench'),
    );
    final viewModel = _viewModel(container);

    await tester.runAsync(
      () => viewModel.generateWorkoutPlan({'goal': 'build'}),
    );

    final state = _state(container);
    expect(state.isLoading, isFalse);
    expect(state.errorMessage, isEmpty);
    expect(state.plan, isNotNull);
    expect(state.plan!.description, contains('3x10 bench'));
    expect(state.plan!.description, isNot(contains('#')));
    expect(state.plan!.description, isNot(contains('*')));
    expect(state.plan!.title, 'Push');
    expect(
        state.plan!.subtitle, AppLocalizationsEn().aiWorkoutGeneratedSubtitle);
  });

  testWidgets('generateWorkoutPlan sends the explicit prompt to the service',
      (tester) async {
    final (service, adapter) = riverRecording('# Push\n**3x10** bench');
    final container = await _pumpHost(tester, service: service);
    final viewModel = _viewModel(container);
    const inputs = <String, String>{
      'Age': '30',
      'Goal': 'build muscle',
      'Days': '4',
    };

    await tester.runAsync(() => viewModel.generateWorkoutPlan(inputs));

    final prompt = lastPrompt(adapter);
    expect(prompt, contains('workout plan'));
    for (final entry in inputs.entries) {
      expect(prompt, contains('${entry.key}: ${entry.value}'));
    }
    expect(prompt, contains('Title:'));
    expect(prompt, contains('Description:'));
    expect(prompt, contains('English'));
  });

  testWidgets('generateWorkoutPlan uses the active app language',
      (tester) async {
    final (service, adapter) = riverRecording('# Push\n**3x10** bench');
    final container = await _pumpHost(tester, service: service);
    await container.read(localeProvider.notifier).setLocale(const Locale('ar'));
    final viewModel = _viewModel(container);

    await tester.runAsync(
      () => viewModel.generateWorkoutPlan({'Age': '30'}),
    );

    expect(lastPrompt(adapter), contains('Arabic'));
  });

  testWidgets('generateWorkoutPlan rejects a refusal reply', (tester) async {
    final container = await _pumpHost(
      tester,
      service: riverReturning('As an AI I cannot create that plan.'),
    );
    final viewModel = _viewModel(container);

    await tester.runAsync(
      () => viewModel.generateWorkoutPlan({'goal': 'build'}),
    );

    final state = _state(container);
    expect(state.isLoading, isFalse);
    expect(state.errorMessage, AppLocalizationsEn().aiWorkoutGenerateFailed);
    expect(state.plan, isNull);
  });

  testWidgets('generateWorkoutPlan rejects an oversized reply', (tester) async {
    final container = await _pumpHost(
      tester,
      service: riverReturning('x' * 20001),
    );
    final viewModel = _viewModel(container);

    await tester.runAsync(
      () => viewModel.generateWorkoutPlan({'goal': 'build'}),
    );

    final state = _state(container);
    expect(state.isLoading, isFalse);
    expect(state.errorMessage, AppLocalizationsEn().aiWorkoutGenerateFailed);
    expect(state.plan, isNull);
  });

  testWidgets(
      'generateWorkoutPlan reports the failure message and clears loading',
      (tester) async {
    final container = await _pumpHost(
      tester,
      service: riverWithNoChoices(),
    );
    final viewModel = _viewModel(container);

    await tester.runAsync(
      () => viewModel.generateWorkoutPlan({'goal': 'build'}),
    );

    final state = _state(container);
    expect(state.isLoading, isFalse);
    expect(state.errorMessage, AppLocalizationsEn().aiWorkoutGenerateFailed);
    expect(state.plan, isNull);
  });

  test('a reply that lands after a logout is discarded', () async {
    final reply = Completer<String>();
    final container = _container(_PendingRiverAiService(reply));
    final viewModel = _viewModel(container);

    final pending =
        viewModel.generateWorkoutPlan(<String, String>{'Age': '30'});
    viewModel.clearAccountState();
    reply.complete('Title: Hidden plan\nDescription: Must not appear.');

    await pending;

    final state = _state(container);
    expect(state.plan, isNull);
    expect(state.errorMessage, isEmpty);
  });

  testWidgets('saveWorkoutPlan stores the same plan only once', (tester) async {
    final container = await _pumpHost(
      tester,
      service: riverReturning('x'),
    );
    final viewModel = _viewModel(container);
    viewModel.setWorkoutPlan(
      WorkoutPlan(
        title: 'Build',
        subtitle: 'Week 1',
        description: 'Day 1',
      ),
    );

    expect(await viewModel.saveWorkoutPlan(), isTrue);
    expect(await viewModel.saveWorkoutPlan(), isTrue);
    await tester.pumpAndSettle();

    expect(viewModel.getSavedWorkoutPlans(), hasLength(1));
  });

  testWidgets('saveWorkoutPlan rolls back when the write fails',
      (tester) async {
    final container = await _pumpHost(
      tester,
      service: riverReturning('x'),
    );
    final viewModel = _viewModel(container);
    WorkoutPlanViewModel.writeOverride = (key, value) async {
      throw Exception('disk full');
    };
    viewModel.setWorkoutPlan(
      WorkoutPlan(
        title: 'Build',
        subtitle: 'Week 1',
        description: 'Day 1',
      ),
    );

    expect(await viewModel.saveWorkoutPlan(), isFalse);
    expect(viewModel.getSavedWorkoutPlans(), isEmpty);
    await tester.pumpAndSettle();
  });

  testWidgets('deleteWorkoutPlan rolls back when the write fails',
      (tester) async {
    final container = await _pumpHost(
      tester,
      service: riverReturning('x'),
    );
    final viewModel = _viewModel(container);
    viewModel.workoutPlanStorage.writeInMemory('workoutPlans', <Object>[
      {'title': 'Keep', 'subtitle': 'S', 'description': 'D'},
    ]);
    WorkoutPlanViewModel.writeOverride = (key, value) async {
      throw Exception('disk full');
    };

    expect(await viewModel.deleteWorkoutPlan(0), isFalse);
    expect(viewModel.getSavedWorkoutPlans().single.title, 'Keep');
    await tester.pumpAndSettle();
  });

  testWidgets('getSavedWorkoutPlans maps every stored entry', (tester) async {
    final container = await _pumpHost(
      tester,
      service: riverReturning('x'),
    );
    final viewModel = _viewModel(container);
    viewModel.workoutPlanStorage.write('workoutPlans', <Object>[
      {'title': 'One', 'subtitle': 'S1', 'description': 'D1'},
      {'title': 'Two', 'subtitle': 'S2', 'description': 'D2'},
    ]);

    final saved = viewModel.getSavedWorkoutPlans();

    expect(saved, hasLength(2));
    expect(saved.first.title, 'One');
    expect(
        saved.last.subtitle, AppLocalizationsEn().aiWorkoutGeneratedSubtitle);
    expect(saved.last.description, 'D2');
  });

  testWidgets('getSavedWorkoutPlans skips malformed entries', (tester) async {
    final container = await _pumpHost(
      tester,
      service: riverReturning('x'),
    );
    final viewModel = _viewModel(container);
    viewModel.workoutPlanStorage.write('workoutPlans', <Object>[
      {'title': 'One', 'subtitle': 'S1', 'description': 'D1'},
      {'title': 'Two'},
      'not a map',
    ]);

    final saved = viewModel.getSavedWorkoutPlans();

    expect(saved, hasLength(1));
    expect(saved.single.title, 'One');
  });

  testWidgets('getSavedWorkoutPlans survives a corrupt storage container',
      (tester) async {
    final container = await _pumpHost(
      tester,
      service: riverReturning('x'),
    );
    final viewModel = _viewModel(container);
    viewModel.workoutPlanStorage.write('workoutPlans', 'not-a-list');

    expect(tester.takeException(), isNull);
    expect(viewModel.getSavedWorkoutPlans(), isEmpty);
  });

  testWidgets('getSavedWorkoutPlans is empty when nothing is stored',
      (tester) async {
    final container = await _pumpHost(
      tester,
      service: riverReturning('x'),
    );
    final viewModel = _viewModel(container);

    expect(viewModel.getSavedWorkoutPlans(), isEmpty);
  });

  testWidgets(
      'a plan saved in English shows the Arabic subtitle after a locale change',
      (tester) async {
    final english = await AppLocalizations.delegate.load(const Locale('en'));
    final arabic = await AppLocalizations.delegate.load(const Locale('ar'));
    final container = await _pumpHost(
      tester,
      service: riverReturning('x'),
    );
    final viewModel = _viewModel(container);

    await container.read(localeProvider.notifier).setLocale(const Locale('en'));
    viewModel.setWorkoutPlan(
      WorkoutPlan(
        title: 'Build',
        subtitle: english.aiWorkoutGeneratedSubtitle,
        description: 'Day 1',
      ),
    );
    expect(await viewModel.saveWorkoutPlan(), isTrue);
    await tester.pumpAndSettle();

    await container.read(localeProvider.notifier).setLocale(const Locale('ar'));
    final saved = viewModel.getSavedWorkoutPlans().single;

    expect(saved.subtitle, arabic.aiWorkoutGeneratedSubtitle);
    expect(saved.subtitle, isNot(english.aiWorkoutGeneratedSubtitle));
  });
}
