import 'dart:async';

import 'package:fitness_workout_app_1/core/services/river_ai_service.dart';
import 'package:fitness_workout_app_1/core/settings/locale_controller.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/river_workout/models/workout_plan_model.dart';
import 'package:fitness_workout_app_1/river_workout/viewmodels/workout_plan_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../support/fake_river.dart';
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
    WorkoutPlanViewModel.writeOverride = null;
    await GetStorage().erase();
    Get.reset();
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
    expect(viewModel.workoutPlan.value!.title, 'Push');
    expect(
      viewModel.workoutPlan.value!.subtitle,
      AppStrings.aiWorkoutGeneratedSubtitle,
    );
  });

  testWidgets('generateWorkoutPlan sends the explicit prompt to the service',
      (tester) async {
    await _pumpHost(tester);
    final (service, adapter) = riverRecording('# Push\n**3x10** bench');
    final viewModel = WorkoutPlanViewModel(aiService: service);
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
    await _pumpHost(tester);
    Get.put(LocaleController()).locale.value = const Locale('ar');
    final (service, adapter) = riverRecording('# Push\n**3x10** bench');
    final viewModel = WorkoutPlanViewModel(aiService: service);

    await tester.runAsync(
      () => viewModel.generateWorkoutPlan({'Age': '30'}),
    );

    expect(lastPrompt(adapter), contains('Arabic'));
  });

  testWidgets('generateWorkoutPlan rejects a refusal reply', (tester) async {
    await _pumpHost(tester);
    final viewModel = WorkoutPlanViewModel(
      aiService: riverReturning('As an AI I cannot create that plan.'),
    );

    await tester.runAsync(
      () => viewModel.generateWorkoutPlan({'goal': 'build'}),
    );

    expect(viewModel.isLoading.value, isFalse);
    expect(viewModel.errorMessage.value, AppStrings.aiWorkoutGenerateFailed);
    expect(viewModel.workoutPlan.value, isNull);
  });

  testWidgets('generateWorkoutPlan rejects an oversized reply', (tester) async {
    await _pumpHost(tester);
    final viewModel =
        WorkoutPlanViewModel(aiService: riverReturning('x' * 20001));

    await tester.runAsync(
      () => viewModel.generateWorkoutPlan({'goal': 'build'}),
    );

    expect(viewModel.isLoading.value, isFalse);
    expect(viewModel.errorMessage.value, AppStrings.aiWorkoutGenerateFailed);
    expect(viewModel.workoutPlan.value, isNull);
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

  test('a reply that lands after a logout is discarded', () async {
    final reply = Completer<String>();
    final viewModel = WorkoutPlanViewModel(
      aiService: _PendingRiverAiService(reply),
    );

    final pending =
        viewModel.generateWorkoutPlan(<String, String>{'Age': '30'});
    viewModel.clearAccountState();
    reply.complete('Title: Hidden plan\nDescription: Must not appear.');

    await pending;

    expect(viewModel.workoutPlan.value, isNull);
    expect(viewModel.errorMessage.value, isEmpty);
  });

  testWidgets('saveWorkoutPlan stores the same plan only once', (tester) async {
    await _pumpHost(tester);
    final viewModel = WorkoutPlanViewModel(aiService: riverReturning('x'));
    viewModel.workoutPlan.value = WorkoutPlan(
      title: 'Build',
      subtitle: 'Week 1',
      description: 'Day 1',
    );

    expect(await viewModel.saveWorkoutPlan(), isTrue);
    expect(await viewModel.saveWorkoutPlan(), isTrue);
    await tester.pumpAndSettle();

    expect(viewModel.getSavedWorkoutPlans(), hasLength(1));
  });

  testWidgets('saveWorkoutPlan rolls back when the write fails',
      (tester) async {
    await _pumpHost(tester);
    final viewModel = WorkoutPlanViewModel(aiService: riverReturning('x'));
    WorkoutPlanViewModel.writeOverride = (key, value) async {
      throw Exception('disk full');
    };
    viewModel.workoutPlan.value = WorkoutPlan(
      title: 'Build',
      subtitle: 'Week 1',
      description: 'Day 1',
    );

    expect(await viewModel.saveWorkoutPlan(), isFalse);
    expect(viewModel.getSavedWorkoutPlans(), isEmpty);
    await tester.pumpAndSettle();
  });

  testWidgets('deleteWorkoutPlan rolls back when the write fails',
      (tester) async {
    await _pumpHost(tester);
    final viewModel = WorkoutPlanViewModel(aiService: riverReturning('x'));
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

  testWidgets('deleteWorkoutPlan removes the plan the saved page shows',
      (tester) async {
    await _pumpHost(tester);
    final viewModel = WorkoutPlanViewModel(aiService: riverReturning('x'));
    final stored = <Object>[
      {'title': 'Broken'},
      {'title': 'Plan A', 'description': 'Day A'},
      {'title': 'Plan B', 'description': 'Day B'},
    ];

    await viewModel.workoutPlanStorage.write('workoutPlans', stored);
    expect(await viewModel.deleteWorkoutPlan(0), isTrue);
    expect(
      viewModel.getSavedWorkoutPlans().map((plan) => plan.title),
      <String>['Plan B'],
    );

    await viewModel.workoutPlanStorage.write('workoutPlans', stored);
    expect(await viewModel.deleteWorkoutPlan(1), isTrue);
    expect(
      viewModel.getSavedWorkoutPlans().map((plan) => plan.title),
      <String>['Plan A'],
    );
    await tester.pumpAndSettle();
  });

  testWidgets('deleteWorkoutPlan rejects an index outside the visible list',
      (tester) async {
    await _pumpHost(tester);
    final viewModel = WorkoutPlanViewModel(aiService: riverReturning('x'));
    await viewModel.workoutPlanStorage.write('workoutPlans', <Object>[
      {'title': 'Broken'},
      {'title': 'Plan A', 'description': 'Day A'},
      {'title': 'Plan B', 'description': 'Day B'},
    ]);

    expect(await viewModel.deleteWorkoutPlan(-1), isFalse);
    expect(await viewModel.deleteWorkoutPlan(2), isFalse);
    expect(await viewModel.deleteWorkoutPlan(99), isFalse);
    expect(
      viewModel.getSavedWorkoutPlans().map((plan) => plan.title),
      <String>['Plan A', 'Plan B'],
    );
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
    expect(saved.last.subtitle, AppStrings.aiWorkoutGeneratedSubtitle);
    expect(saved.last.description, 'D2');
  });

  testWidgets('getSavedWorkoutPlans skips malformed entries', (tester) async {
    await _pumpHost(tester);
    final viewModel = WorkoutPlanViewModel(aiService: riverReturning('x'));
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
    await _pumpHost(tester);
    final viewModel = WorkoutPlanViewModel(aiService: riverReturning('x'));
    viewModel.workoutPlanStorage.write('workoutPlans', 'not-a-list');

    expect(tester.takeException(), isNull);
    expect(viewModel.getSavedWorkoutPlans(), isEmpty);
  });

  testWidgets('getSavedWorkoutPlans is empty when nothing is stored',
      (tester) async {
    await _pumpHost(tester);
    final viewModel = WorkoutPlanViewModel(aiService: riverReturning('x'));

    expect(viewModel.getSavedWorkoutPlans(), isEmpty);
  });

  testWidgets(
      'a plan saved in English shows the Arabic subtitle after a locale change',
      (tester) async {
    await _pumpHost(tester);
    final english = await AppLocalizations.delegate.load(const Locale('en'));
    final arabic = await AppLocalizations.delegate.load(const Locale('ar'));
    addTearDown(() => AppStrings.attach(english));
    final viewModel = WorkoutPlanViewModel(aiService: riverReturning('x'));

    AppStrings.attach(english);
    viewModel.workoutPlan.value = WorkoutPlan(
      title: 'Build',
      subtitle: AppStrings.aiWorkoutGeneratedSubtitle,
      description: 'Day 1',
    );
    expect(await viewModel.saveWorkoutPlan(), isTrue);
    await tester.pumpAndSettle();

    AppStrings.attach(arabic);
    final saved = viewModel.getSavedWorkoutPlans().single;

    expect(saved.subtitle, arabic.aiWorkoutGeneratedSubtitle);
    expect(saved.subtitle, isNot(english.aiWorkoutGeneratedSubtitle));
  });
}
