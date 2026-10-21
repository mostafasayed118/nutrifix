import 'package:fitness_workout_app_1/core/models/river_ai_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('catalog contains the four models in order', () {
    expect(RiverAiModel.available.map((model) => model.id).toList(), [
      'deepseek-ai/DeepSeek-V4.1-Flash',
      'deepseek-ai/DeepSeek-V4.1-Flash-1017',
      'zai-org/GLM-5.3-Flash',
      'nvidia/NVIDIA-Nemotron-3.5-Super-VL-120B-A12B-NVFP4',
    ]);
    expect(RiverAiModel.available.map((model) => model.label).toList(), [
      'DeepSeek V4.1 Flash',
      'DeepSeek V4.1 Flash 1017',
      'GLM 5.3 Flash',
      'Nemotron 3.5 Super VL',
    ]);
  });

  test('defaultModel is the first catalog entry', () {
    expect(RiverAiModel.defaultModel, same(RiverAiModel.available.first));
  });

  test('fromId returns the matching model', () {
    for (final model in RiverAiModel.available) {
      expect(RiverAiModel.fromId(model.id), same(model));
    }
  });

  test('fromId falls back to the default for unknown and null ids', () {
    expect(
        RiverAiModel.fromId('unknown/model'), same(RiverAiModel.defaultModel));
    expect(RiverAiModel.fromId(null), same(RiverAiModel.defaultModel));
  });
}
