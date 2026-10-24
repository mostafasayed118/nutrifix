import 'package:fitness_workout_app_1/core/utils/app_logger.dart';
import 'package:get_storage/get_storage.dart';

import '../models/river_ai_model.dart';

class AiModelStore {
  static const storageKey = 'river_ai_model';

  static String? _cachedId;
  static bool _storageReady = false;

  static Future<void> init() async {
    await GetStorage.init();
    _storageReady = true;
  }

  static RiverAiModel get selected {
    final cached = _cachedId;
    if (cached != null) {
      return RiverAiModel.fromId(cached);
    }
    if (!_storageReady) {
      return RiverAiModel.defaultModel;
    }
    try {
      final stored = GetStorage().read<String>(storageKey);
      _cachedId = stored;
      return RiverAiModel.fromId(stored);
    } catch (_) {
      return RiverAiModel.defaultModel;
    }
  }

  static void select(RiverAiModel model) {
    _cachedId = model.id;
    if (!_storageReady) {
      return;
    }
    try {
      GetStorage().write(storageKey, model.id);
    } catch (error) {
      AppLogger.error('AiModelStore.select', error);
    }
  }

  static void resetForTest() {
    _cachedId = null;
  }
}
