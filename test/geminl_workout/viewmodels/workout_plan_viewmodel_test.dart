import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/geminl_workout/viewmodels/workout_plan_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../support/fake_river.dart';
import '../../support/temp_storage.dart';

Future<void> _pumpHost(WidgetTester tester) async {
  await tester.pumpWidget(
    const GetMaterialApp(home: Scaffold(body: SizedBox())),
  );
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedGetStorage('workout_plan_viewmodel');
  });

  setUp(() async {
    await GetStorage().erase();
    Get.reset();
  });

  testWidgets('generateWorkoutPlan parses the reply and clears loading',
      (tester) async {
    await _pumpHost(tester);
    final viewModel = WorkoutPlanViewModel(
      aiService: riverReturning('# Push\n**3x10** bench'),
    );

    await tester.runAsync(
      () => viewModel.generateWorkoutPlan({'goal': 'build'}),
    );

    expect(viewModel.isLoading.value, isFalse);
    expect(viewModel.errorMessage.value, isEmpty);
    expect(viewModel.workoutPlan.value, isNotNull);
    expect(viewModel.workoutPlan.value!.description, contains('3x10 bench'));
    expect(viewModel.workoutPlan.value!.description, isNot(contains('#')));
    expect(viewModel.workoutPlan.value!.description, isNot(contains('*')));
    expect(
      viewModel.workoutPlan.value!.title,
      AppStrings.aiWorkoutGeneratedTitle,
    );
    expect(
      viewModel.workoutPlan.value!.subtitle,
      AppStrings.aiWorkoutGeneratedSubtitle,
    );
  });

  testWidgets(
      'generateWorkoutPlan reports the failure message and clears loading',
      (tester) async {
    await _pumpHost(tester);
    final viewModel = WorkoutPlanViewModel(aiService: riverWithNoChoices());

    await tester.runAsync(
      () => viewModel.generateWorkoutPlan({'goal': 'build'}),
    );

    expect(viewModel.isLoading.value, isFalse);
    expect(viewModel.errorMessage.value, AppStrings.aiWorkoutGenerateFailed);
    expect(viewModel.workoutPlan.value, isNull);
  });

  testWidgets('getSavedWorkoutPlans maps every stored entry', (tester) async {
    await _pumpHost(tester);
    final viewModel = WorkoutPlanViewModel(aiService: riverReturning('x'));
    viewModel.workoutPlanStorage.write('workoutPlans', <Object>[
      {'title': 'One', 'subtitle': 'S1', 'description': 'D1'},
      {'title': 'Two', 'subtitle': 'S2', 'description': 'D2'},
    ]);

    final saved = viewModel.getSavedWorkoutPlans();

    expect(saved, hasLength(2));
    expect(saved.first.title, 'One');
    expect(saved.last.subtitle, 'S2');
    expect(saved.last.description, 'D2');
  });

  testWidgets('getSavedWorkoutPlans is empty when nothing is stored',
      (tester) async {
    await _pumpHost(tester);
    final viewModel = WorkoutPlanViewModel(aiService: riverReturning('x'));

    expect(viewModel.getSavedWorkoutPlans(), isEmpty);
  });
}
