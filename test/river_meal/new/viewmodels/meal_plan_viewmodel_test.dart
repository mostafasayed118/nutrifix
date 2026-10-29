import 'dart:async';

import 'package:fitness_workout_app_1/core/services/river_ai_service.dart';
import 'package:fitness_workout_app_1/core/settings/locale_controller.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/river_meal/new/models/meal_plan_model.dart';
import 'package:fitness_workout_app_1/river_meal/new/viewmodels/meal_plan_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../support/fake_river.dart';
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

Future<void> _pumpHost(WidgetTester tester) async {
  await tester.pumpWidget(
    const GetMaterialApp(home: Scaffold(body: SizedBox())),
  );
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedGetStorage('meal_plan_viewmodel');
  });

  setUp(() async {
    MealPlanViewModel.writeOverride = null;
    await GetStorage().erase();
    Get.reset();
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
    await _pumpHost(tester);
    final viewModel = MealPlanViewModel(
      aiService: riverReturning('# Plan\n**Day 1** oats'),
    );

    await tester.runAsync(
      () => viewModel.generateMealPlan({'goal': 'cut'}),
    );

    expect(viewModel.isLoading.value, isFalse);
    expect(viewModel.errorMessage.value, isEmpty);
    expect(viewModel.mealPlans.value, isNotNull);
    expect(viewModel.mealPlans.value!.description, contains('Day 1 oats'));
    expect(viewModel.mealPlans.value!.description, isNot(contains('#')));
    expect(viewModel.mealPlans.value!.description, isNot(contains('*')));
    expect(viewModel.mealPlans.value!.title, 'Plan');
    expect(
      viewModel.mealPlans.value!.subtitle,
      AppStrings.aiMealGeneratedSubtitle,
    );
  });

  testWidgets('generateMealPlan sends the explicit prompt to the service',
      (tester) async {
    await _pumpHost(tester);
    final (service, adapter) = riverRecording('# Plan\n**Day 1** oats');
    final viewModel = MealPlanViewModel(aiService: service);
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
    await _pumpHost(tester);
    Get.put(LocaleController()).locale.value = const Locale('ar');
    final (service, adapter) = riverRecording('# Plan\n**Day 1** oats');
    final viewModel = MealPlanViewModel(aiService: service);

    await tester.runAsync(
      () => viewModel.generateMealPlan({'Age': '30'}),
    );

    expect(lastPrompt(adapter), contains('Arabic'));
  });

  testWidgets('generateMealPlan rejects a refusal reply', (tester) async {
    await _pumpHost(tester);
    final viewModel = MealPlanViewModel(
      aiService: riverReturning("I'm sorry, I can't help with that."),
    );

    await tester.runAsync(
      () => viewModel.generateMealPlan({'goal': 'cut'}),
    );

    expect(viewModel.isLoading.value, isFalse);
    expect(viewModel.errorMessage.value, AppStrings.aiMealGenerateFailed);
    expect(viewModel.mealPlans.value, isNull);
  });

  testWidgets('generateMealPlan rejects an oversized reply', (tester) async {
    await _pumpHost(tester);
    final viewModel = MealPlanViewModel(aiService: riverReturning('x' * 20001));

    await tester.runAsync(
      () => viewModel.generateMealPlan({'goal': 'cut'}),
    );

    expect(viewModel.isLoading.value, isFalse);
    expect(viewModel.errorMessage.value, AppStrings.aiMealGenerateFailed);
    expect(viewModel.mealPlans.value, isNull);
  });

  testWidgets('generateMealPlan reports the failure message and clears loading',
      (tester) async {
    await _pumpHost(tester);
    final viewModel = MealPlanViewModel(aiService: riverWithNoChoices());

    await tester.runAsync(
      () => viewModel.generateMealPlan({'goal': 'cut'}),
    );

    expect(viewModel.isLoading.value, isFalse);
    expect(viewModel.errorMessage.value, AppStrings.aiMealGenerateFailed);
    expect(viewModel.mealPlans.value, isNull);
  });

  test('a reply that lands after a logout is discarded', () async {
    final reply = Completer<String>();
    final viewModel = MealPlanViewModel(
      aiService: _PendingRiverAiService(reply),
    );

    final pending = viewModel.generateMealPlan(<String, String>{'Age': '30'});
    viewModel.clearAccountState();
    reply.complete('Title: Hidden plan\nDescription: Must not appear.');

    await pending;

    expect(viewModel.mealPlans.value, isNull);
    expect(viewModel.errorMessage.value, isEmpty);
  });

  testWidgets('saveMealPlan stores the same plan only once', (tester) async {
    await _pumpHost(tester);
    final viewModel = MealPlanViewModel(aiService: riverReturning('x'));
    viewModel.mealPlans.value = MealPlan(
      title: 'Cut',
      subtitle: 'Week 1',
      description: 'Day 1',
    );

    expect(await viewModel.saveMealPlan(), isTrue);
    expect(await viewModel.saveMealPlan(), isTrue);
    await tester.pumpAndSettle();

    expect(viewModel.getSavedMealPlans(), hasLength(1));
  });

  testWidgets('saveMealPlan rolls back when the write fails', (tester) async {
    await _pumpHost(tester);
    final viewModel = MealPlanViewModel(aiService: riverReturning('x'));
    MealPlanViewModel.writeOverride = (key, value) async {
      throw Exception('disk full');
    };
    viewModel.mealPlans.value = MealPlan(
      title: 'Cut',
      subtitle: 'Week 1',
      description: 'Day 1',
    );

    expect(await viewModel.saveMealPlan(), isFalse);
    expect(viewModel.getSavedMealPlans(), isEmpty);
    await tester.pumpAndSettle();
  });

  testWidgets('deleteMealPlan rolls back when the write fails', (tester) async {
    await _pumpHost(tester);
    final viewModel = MealPlanViewModel(aiService: riverReturning('x'));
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

  testWidgets('deleteMealPlan removes the plan the saved page shows',
      (tester) async {
    await _pumpHost(tester);
    final viewModel = MealPlanViewModel(aiService: riverReturning('x'));
    final stored = <Object>[
      {'title': 'Broken'},
      {'title': 'Plan A', 'description': 'Day A'},
      {'title': 'Plan B', 'description': 'Day B'},
    ];

    await viewModel.mealPlanStorage.write('mealPlans', stored);
    expect(await viewModel.deleteMealPlan(0), isTrue);
    expect(
      viewModel.getSavedMealPlans().map((plan) => plan.title),
      <String>['Plan B'],
    );

    await viewModel.mealPlanStorage.write('mealPlans', stored);
    expect(await viewModel.deleteMealPlan(1), isTrue);
    expect(
      viewModel.getSavedMealPlans().map((plan) => plan.title),
      <String>['Plan A'],
    );
    await tester.pumpAndSettle();
  });

  testWidgets('deleteMealPlan rejects an index outside the visible list',
      (tester) async {
    await _pumpHost(tester);
    final viewModel = MealPlanViewModel(aiService: riverReturning('x'));
    await viewModel.mealPlanStorage.write('mealPlans', <Object>[
      {'title': 'Broken'},
      {'title': 'Plan A', 'description': 'Day A'},
      {'title': 'Plan B', 'description': 'Day B'},
    ]);

    expect(await viewModel.deleteMealPlan(-1), isFalse);
    expect(await viewModel.deleteMealPlan(2), isFalse);
    expect(await viewModel.deleteMealPlan(99), isFalse);
    expect(
      viewModel.getSavedMealPlans().map((plan) => plan.title),
      <String>['Plan A', 'Plan B'],
    );
  });

  testWidgets('getSavedMealPlans maps every stored entry', (tester) async {
    await _pumpHost(tester);
    final viewModel = MealPlanViewModel(aiService: riverReturning('x'));
    viewModel.mealPlanStorage.write('mealPlans', <Object>[
      {'title': 'One', 'subtitle': 'S1', 'description': 'D1'},
      {'title': 'Two', 'subtitle': 'S2', 'description': 'D2'},
    ]);

    final saved = viewModel.getSavedMealPlans();

    expect(saved, hasLength(2));
    expect(saved.first.title, 'One');
    expect(saved.last.subtitle, AppStrings.aiMealGeneratedSubtitle);
    expect(saved.last.description, 'D2');
  });

  testWidgets('getSavedMealPlans skips malformed entries', (tester) async {
    await _pumpHost(tester);
    final viewModel = MealPlanViewModel(aiService: riverReturning('x'));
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
    await _pumpHost(tester);
    final viewModel = MealPlanViewModel(aiService: riverReturning('x'));

    expect(viewModel.getSavedMealPlans(), isEmpty);
  });

  testWidgets('getSavedMealPlans survives a corrupt storage container',
      (tester) async {
    await _pumpHost(tester);
    final viewModel = MealPlanViewModel(aiService: riverReturning('x'));
    viewModel.mealPlanStorage.write('mealPlans', 'not-a-list');

    expect(tester.takeException(), isNull);
    expect(viewModel.getSavedMealPlans(), isEmpty);
  });

  testWidgets(
      'a plan saved in English shows the Arabic subtitle after a locale change',
      (tester) async {
    await _pumpHost(tester);
    final english = await AppLocalizations.delegate.load(const Locale('en'));
    final arabic = await AppLocalizations.delegate.load(const Locale('ar'));
    addTearDown(() => AppStrings.attach(english));
    final viewModel = MealPlanViewModel(aiService: riverReturning('x'));

    AppStrings.attach(english);
    viewModel.mealPlans.value = MealPlan(
      title: 'Cut',
      subtitle: AppStrings.aiMealGeneratedSubtitle,
      description: 'Day 1',
    );
    expect(await viewModel.saveMealPlan(), isTrue);
    await tester.pumpAndSettle();

    AppStrings.attach(arabic);
    final saved = viewModel.getSavedMealPlans().single;

    expect(saved.subtitle, arabic.aiMealGeneratedSubtitle);
    expect(saved.subtitle, isNot(english.aiMealGeneratedSubtitle));
  });
}
