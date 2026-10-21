import 'package:fitness_workout_app_1/core/models/river_ai_model.dart';
import 'package:fitness_workout_app_1/core/settings/ai_model_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(AiModelStore.resetForTest);
  tearDown(AiModelStore.resetForTest);

  test('defaults to the default model', () {
    expect(AiModelStore.selected, same(RiverAiModel.defaultModel));
  });

  test('select changes the selected model', () {
    AiModelStore.select(RiverAiModel.available[2]);

    expect(AiModelStore.selected.id, 'zai-org/GLM-5.3-Flash');
  });

  test('an unknown persisted id cannot break selection', () {
    AiModelStore.select(const RiverAiModel('unknown/model', 'Unknown'));

    expect(AiModelStore.selected, same(RiverAiModel.defaultModel));
  });
}
