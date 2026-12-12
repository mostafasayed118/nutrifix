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
import 'package:nutrifix/river_meal/features/models/meal_plan_model.dart';
import 'package:nutrifix/river_meal/features/viewmodels/meal_plan_viewmodel.dart';

import '../../../support/fake_river.dart';
import '../../../support/pump_app.dart';
import '../../../support/temp_storage.dart';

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

MealPlanViewModel _viewModel(ProviderContainer container) =>
    container.read(mealPlanProvider.notifier);

MealPlanState _state(ProviderContainer container) =>
    container.read(mealPlanProvider);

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
    await initIsolatedAppStorage('meal_plan_viewmodel');
  });

  setUp(() async {
    MealPlanViewModel.writeOverride = null;
    LocaleController.resetForTest();
    await AppStorage().erase();
  });

  tearDown(() {
    MealPlanViewModel.writeOverride = null;
  });

  test('buildMealPlanPrompt carries the task, fields, format and language', () {
    const inputs = <String, String>{
      'Age': '30',
      'Height': '180',
      'Weight': '75',
      'Fitness Goal': 'cut',
    };

    final prompt = buildMealPlanPrompt(inputs, languageCode: 'ar');

    expect(prompt, contains('meal plan'));
    for (final entry in inputs.entries) {
      expect(prompt, contains('${entry.key}: ${entry.value}'));
    }
    expect(prompt, contains('Title:'));
    expect(prompt, contains('Description:'));
    expect(prompt, contains('Arabic'));
    expect(prompt, contains('ar'));
  });

  testWidgets('generateMealPlan parses the reply and clears loading',
      (tester) async {
    final container = await _pumpHost(
      tester,
      service: riverReturning('# Plan\n**Day 1** oats'),
    );
    final viewModel = _viewModel(container);

    await tester.runAsync(
      () => viewModel.generateMealPlan({'goal': 'cut'}),
    );

    final state = _state(container);
    expect(state.isLoading, isFalse);
    expect(state.errorMessage, isEmpty);
    expect(state.plan, isNotNull);
    expect(state.plan!.description, contains('Day 1 oats'));
    expect(state.plan!.description, isNot(contains('#')));
    expect(state.plan!.description, isNot(contains('*')));
    expect(state.plan!.title, 'Plan');
    expect(state.plan!.subtitle, AppLocalizationsEn().aiMealGeneratedSubtitle);
  });

  testWidgets('generateMealPlan sends the explicit prompt to the service',
      (tester) async {
    final (service, adapter) = riverRecording('# Plan\n**Day 1** oats');
    final container = await _pumpHost(tester, service: service);
    final viewModel = _viewModel(container);
    const inputs = <String, String>{
      'Age': '30',
      'Height': '180',
      'Fitness Goal': 'cut',
    };

    await tester.runAsync(() => viewModel.generateMealPlan(inputs));

    final prompt = lastPrompt(adapter);
    expect(prompt, contains('meal plan'));
    for (final entry in inputs.entries) {
      expect(prompt, contains('${entry.key}: ${entry.value}'));
    }
    expect(prompt, contains('Title:'));
    expect(prompt, contains('Description:'));
    expect(prompt, contains('English'));
  });

  testWidgets('generateMealPlan uses the active app language', (tester) async {
    final (service, adapter) = riverRecording('# Plan\n**Day 1** oats');
    final container = await _pumpHost(tester, service: service);
    await container.read(localeProvider.notifier).setLocale(const Locale('ar'));
    final viewModel = _viewModel(container);

    await tester.runAsync(
      () => viewModel.generateMealPlan({'Age': '30'}),
    );

    expect(lastPrompt(adapter), contains('Arabic'));
  });

  testWidgets('generateMealPlan rejects a refusal reply', (tester) async {
    final container = await _pumpHost(
      tester,
      service: riverReturning("I'm sorry, I can't help with that."),
    );
    final viewModel = _viewModel(container);

    await tester.runAsync(
      () => viewModel.generateMealPlan({'goal': 'cut'}),
    );

    final state = _state(container);
    expect(state.isLoading, isFalse);
    expect(state.errorMessage, AppLocalizationsEn().aiMealGenerateFailed);
    expect(state.plan, isNull);
  });

  testWidgets('generateMealPlan rejects an oversized reply', (tester) async {
    final container = await _pumpHost(
      tester,
      service: riverReturning('x' * 20001),
    );
    final viewModel = _viewModel(container);

    await tester.runAsync(
      () => viewModel.generateMealPlan({'goal': 'cut'}),
    );

    final state = _state(container);
    expect(state.isLoading, isFalse);
    expect(state.errorMessage, AppLocalizationsEn().aiMealGenerateFailed);
    expect(state.plan, isNull);
  });

  testWidgets('generateMealPlan reports the failure message and clears loading',
      (tester) async {
    final container = await _pumpHost(
      tester,
      service: riverWithNoChoices(),
    );
    final viewModel = _viewModel(container);

    await tester.runAsync(
      () => viewModel.generateMealPlan({'goal': 'cut'}),
    );

    final state = _state(container);
    expect(state.isLoading, isFalse);
    expect(state.errorMessage, AppLocalizationsEn().aiMealGenerateFailed);
    expect(state.plan, isNull);
  });

  test('a reply that lands after a logout is discarded', () async {
    final reply = Completer<String>();
    final container = _container(_PendingRiverAiService(reply));
    final viewModel = _viewModel(container);

    final pending = viewModel.generateMealPlan(<String, String>{'Age': '30'});
    viewModel.clearAccountState();
    reply.complete('Title: Hidden plan\nDescription: Must not appear.');

    await pending;

    final state = _state(container);
    expect(state.plan, isNull);
    expect(state.errorMessage, isEmpty);
  });

  testWidgets('saveMealPlan stores the same plan only once', (tester) async {
    final container = await _pumpHost(
      tester,
      service: riverReturning('x'),
    );
    final viewModel = _viewModel(container);
    viewModel.setMealPlan(
      MealPlan(
        title: 'Cut',
        subtitle: 'Week 1',
        description: 'Day 1',
      ),
    );

    expect(await viewModel.saveMealPlan(), isTrue);
    expect(await viewModel.saveMealPlan(), isTrue);
    await tester.pumpAndSettle();

    expect(viewModel.getSavedMealPlans(), hasLength(1));
  });

  testWidgets('saveMealPlan rolls back when the write fails', (tester) async {
    final container = await _pumpHost(
      tester,
      service: riverReturning('x'),
    );
    final viewModel = _viewModel(container);
    MealPlanViewModel.writeOverride = (key, value) async {
      throw Exception('disk full');
    };
    viewModel.setMealPlan(
      MealPlan(
        title: 'Cut',
        subtitle: 'Week 1',
        description: 'Day 1',
      ),
    );

    expect(await viewModel.saveMealPlan(), isFalse);
    expect(viewModel.getSavedMealPlans(), isEmpty);
    await tester.pumpAndSettle();
  });

  testWidgets('deleteMealPlan rolls back when the write fails', (tester) async {
    final container = await _pumpHost(
      tester,
      service: riverReturning('x'),
    );
    final viewModel = _viewModel(container);
    viewModel.mealPlanStorage.writeInMemory('mealPlans', <Object>[
      {'title': 'Keep', 'subtitle': 'S', 'description': 'D'},
    ]);
    MealPlanViewModel.writeOverride = (key, value) async {
      throw Exception('disk full');
    };

    expect(await viewModel.deleteMealPlan(0), isFalse);
    expect(viewModel.getSavedMealPlans().single.title, 'Keep');
    await tester.pumpAndSettle();
  });

  testWidgets('getSavedMealPlans maps every stored entry', (tester) async {
    final container = await _pumpHost(
      tester,
      service: riverReturning('x'),
    );
    final viewModel = _viewModel(container);
    viewModel.mealPlanStorage.write('mealPlans', <Object>[
      {'title': 'One', 'subtitle': 'S1', 'description': 'D1'},
      {'title': 'Two', 'subtitle': 'S2', 'description': 'D2'},
    ]);

    final saved = viewModel.getSavedMealPlans();

    expect(saved, hasLength(2));
    expect(saved.first.title, 'One');
    expect(saved.last.subtitle, AppLocalizationsEn().aiMealGeneratedSubtitle);
    expect(saved.last.description, 'D2');
  });

  testWidgets('getSavedMealPlans skips malformed entries', (tester) async {
    final container = await _pumpHost(
      tester,
      service: riverReturning('x'),
    );
    final viewModel = _viewModel(container);
    viewModel.mealPlanStorage.write('mealPlans', <Object>[
      {'title': 'One', 'subtitle': 'S1', 'description': 'D1'},
      {'title': 'Two'},
      'not a map',
    ]);

    final saved = viewModel.getSavedMealPlans();

    expect(saved, hasLength(1));
    expect(saved.single.title, 'One');
  });

  testWidgets('getSavedMealPlans is empty when nothing is stored',
      (tester) async {
    final container = await _pumpHost(
      tester,
      service: riverReturning('x'),
    );
    final viewModel = _viewModel(container);

    expect(viewModel.getSavedMealPlans(), isEmpty);
  });

  testWidgets('getSavedMealPlans survives a corrupt storage container',
      (tester) async {
    final container = await _pumpHost(
      tester,
      service: riverReturning('x'),
    );
    final viewModel = _viewModel(container);
    viewModel.mealPlanStorage.write('mealPlans', 'not-a-list');

    expect(tester.takeException(), isNull);
    expect(viewModel.getSavedMealPlans(), isEmpty);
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
    viewModel.setMealPlan(
      MealPlan(
        title: 'Cut',
        subtitle: english.aiMealGeneratedSubtitle,
        description: 'Day 1',
      ),
    );
    expect(await viewModel.saveMealPlan(), isTrue);
    await tester.pumpAndSettle();

    await container.read(localeProvider.notifier).setLocale(const Locale('ar'));
    final saved = viewModel.getSavedMealPlans().single;

    expect(saved.subtitle, arabic.aiMealGeneratedSubtitle);
    expect(saved.subtitle, isNot(english.aiMealGeneratedSubtitle));
  });
}
