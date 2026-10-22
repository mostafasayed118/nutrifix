import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/geminl_meal/new/viewmodels/meal_plan_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../support/fake_river.dart';
import '../../../support/temp_storage.dart';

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
    await GetStorage().erase();
    Get.reset();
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
    expect(viewModel.mealPlans.value!.title, AppStrings.aiMealGeneratedTitle);
    expect(
      viewModel.mealPlans.value!.subtitle,
      AppStrings.aiMealGeneratedSubtitle,
    );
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
    expect(saved.last.subtitle, 'S2');
    expect(saved.last.description, 'D2');
  });

  testWidgets('getSavedMealPlans is empty when nothing is stored',
      (tester) async {
    await _pumpHost(tester);
    final viewModel = MealPlanViewModel(aiService: riverReturning('x'));

    expect(viewModel.getSavedMealPlans(), isEmpty);
  });
}
