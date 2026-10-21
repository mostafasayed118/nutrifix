class RiverAiModel {
  final String id;
  final String label;

  const RiverAiModel(this.id, this.label);

  static const RiverAiModel defaultModel = RiverAiModel(
    'deepseek-ai/DeepSeek-V4.1-Flash',
    'DeepSeek V4.1 Flash',
  );

  static const List<RiverAiModel> available = [
    defaultModel,
    RiverAiModel(
      'deepseek-ai/DeepSeek-V4.1-Flash-1017',
      'DeepSeek V4.1 Flash 1017',
    ),
    RiverAiModel('zai-org/GLM-5.3-Flash', 'GLM 5.3 Flash'),
    RiverAiModel(
      'nvidia/NVIDIA-Nemotron-3.5-Super-VL-120B-A12B-NVFP4',
      'Nemotron 3.5 Super VL',
    ),
  ];

  static RiverAiModel fromId(String? id) {
    for (final model in available) {
      if (model.id == id) {
        return model;
      }
    }
    return defaultModel;
  }
}
