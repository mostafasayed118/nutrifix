import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/app_routes.dart';
import '../../../core/settings/ai_consent.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_logger.dart';
import '../../../core/utils/app_strings.dart';
import '../models/nutrition_model.dart';
import '../services/nutrition_ai_service.dart';
import '../widgets/error_dialog.dart';

class NutritionState {
  NutritionState({
    this.isLoading = false,
    NutritionModelNew? nutritionData,
    this.savedRequests = const <NutritionModelNew>[],
  }) : nutritionData = nutritionData ?? NutritionModelNew();

  final bool isLoading;
  final NutritionModelNew nutritionData;
  final List<NutritionModelNew> savedRequests;

  NutritionState copyWith({
    bool? isLoading,
    NutritionModelNew? nutritionData,
    List<NutritionModelNew>? savedRequests,
  }) {
    return NutritionState(
      isLoading: isLoading ?? this.isLoading,
      nutritionData: nutritionData ?? this.nutritionData,
      savedRequests: savedRequests ?? this.savedRequests,
    );
  }
}

final NotifierProvider<NutritionControllerNew, NutritionState>
    nutritionProvider =
    NotifierProvider<NutritionControllerNew, NutritionState>(
  NutritionControllerNew.new,
);

class NutritionControllerNew extends Notifier<NutritionState> {
  static const String requestsStorageKey = 'nutritionRequests';

  /// Test seam for simulating storage write failures.
  @visibleForTesting
  static Future<void> Function(String key, Object value)? writeOverride;

  final ImagePicker _picker = ImagePicker();
  final GetStorage _storage = GetStorage();

  late NutritionAiService _aiService;

  /// Bumped by [clearAccountState] so work that started before a logout cannot
  /// write its result into the next account.
  int _accountEpoch = 0;

  @override
  NutritionState build() {
    _aiService = ref.watch(nutritionAiServiceProvider);
    _accountEpoch = 0;
    return NutritionState(savedRequests: _readSavedRequests());
  }

  // Capture image using camera
  Future<void> captureImage(
    BuildContext context, {
    int? navigatorId,
  }) async {
    if (!await AiConsent.ensureAccepted(context)) return;
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1280,
        imageQuality: 75,
      );
      if (pickedFile != null) {
        await _getNutritionValues(pickedFile, navigatorId: navigatorId);
      } else {
        _showNoImageSelected();
      }
    } catch (e) {
      AppLogger.error('NutritionController.captureImage', e);
      _showAnalysisFailed();
    }
  }

  // Load image from gallery
  Future<void> loadImage(
    BuildContext context, {
    int? navigatorId,
  }) async {
    if (!await AiConsent.ensureAccepted(context)) return;
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1280,
        imageQuality: 75,
      );
      if (pickedFile != null) {
        await _getNutritionValues(pickedFile, navigatorId: navigatorId);
      } else {
        _showNoImageSelected();
      }
    } catch (e) {
      AppLogger.error('NutritionController.loadImage', e);
      _showAnalysisFailed();
    }
  }

  // Get nutrition values from River API
  Future<void> _getNutritionValues(
    XFile file, {
    int? navigatorId,
  }) async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true);
    final epoch = _accountEpoch;
    NutritionModelNew? parsed;
    try {
      final result = await _aiService.getNutritionValues(file);
      if (epoch != _accountEpoch || !ref.mounted) {
        return;
      }
      parsed = NutritionModelNew.fromMap(result);
      state = state.copyWith(nutritionData: parsed);
    } catch (e) {
      if (epoch != _accountEpoch || !ref.mounted) {
        return;
      }
      AppLogger.error('NutritionController.getNutritionValues', e);
    } finally {
      if (epoch == _accountEpoch && ref.mounted) {
        state = state.copyWith(isLoading: false);
      }
    }
    if (parsed != null && !parsed.isEmpty) {
      Get.toNamed(AppRoutes.nutritionView, id: navigatorId);
    } else {
      _showAnalysisFailed();
    }
  }

  // Save request
  Future<bool> saveRequest() async {
    final current = state.nutritionData;
    if (current.isEmpty) {
      return false;
    }
    final saved = state.savedRequests;
    final alreadySaved = saved.any(
      (request) =>
          request.title == current.title &&
          request.description == current.description,
    );
    if (alreadySaved) {
      _showSuccess(AppStrings.aiCaloriesRequestSaved);
      return true;
    }
    final epoch = _accountEpoch;
    state = state.copyWith(
      savedRequests: <NutritionModelNew>[...saved, current],
    );
    if (!await _persistSavedRequests(state.savedRequests)) {
      if (epoch != _accountEpoch || !ref.mounted) {
        return false;
      }
      state = state.copyWith(savedRequests: saved);
      _storage.writeInMemory(
        requestsStorageKey,
        saved.map((request) => request.toMap()).toList(),
      );
      _showFailure(AppStrings.aiSaveFailed);
      return false;
    }
    if (!ref.mounted) {
      return false;
    }
    _showSuccess(AppStrings.aiCaloriesRequestSaved);
    return true;
  }

  // Delete request
  Future<bool> deleteRequest(int index) async {
    final saved = state.savedRequests;
    if (index < 0 || index >= saved.length) {
      return false;
    }
    final epoch = _accountEpoch;
    state = state.copyWith(
      savedRequests: <NutritionModelNew>[...saved]..removeAt(index),
    );
    if (!await _persistSavedRequests(state.savedRequests)) {
      if (epoch != _accountEpoch || !ref.mounted) {
        return false;
      }
      state = state.copyWith(savedRequests: saved);
      _storage.writeInMemory(
        requestsStorageKey,
        saved.map((request) => request.toMap()).toList(),
      );
      _showFailure(AppStrings.aiDeleteFailed);
      return false;
    }
    if (!ref.mounted) {
      return false;
    }
    _showSuccess(AppStrings.aiCaloriesRequestDeleted);
    return true;
  }

  /// Drops the in-memory account state after its storage was removed.
  void clearAccountState() {
    _accountEpoch++;
    state = NutritionState();
  }

  /// Seeds the analysed nutrition values; the result page reads them back
  /// through the provider.
  void setNutritionData(NutritionModelNew nutritionData) {
    state = state.copyWith(nutritionData: nutritionData);
  }

  /// Seeds the saved-requests list without touching storage.
  @visibleForTesting
  void setSavedRequests(List<NutritionModelNew> requests) {
    state = state.copyWith(savedRequests: requests);
  }

  /// Forces the loader on or off without running the image-analysis pipeline.
  @visibleForTesting
  void setLoading(bool isLoading) {
    state = state.copyWith(isLoading: isLoading);
  }

  void _showSuccess(String message) {
    Get.snackbar(
      AppStrings.commonSuccess,
      message,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      backgroundColor: AppColor.primarySurface,
      colorText: AppColor.onPrimary,
      borderRadius: 10,
      margin: const EdgeInsets.all(10),
      isDismissible: true,
      shouldIconPulse: true,
      dismissDirection: DismissDirection.horizontal,
      icon: Icon(Icons.check, color: AppColor.onPrimary),
    );
  }

  void _showFailure(String message) {
    Get.snackbar(
      AppStrings.commonError,
      message,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
      backgroundColor: AppColor.red,
      colorText: AppColor.onPrimary,
      borderRadius: 10,
      margin: const EdgeInsets.all(10),
      isDismissible: true,
      shouldIconPulse: true,
      dismissDirection: DismissDirection.horizontal,
      icon: Icon(Icons.error, color: AppColor.onPrimary),
    );
  }

  List<NutritionModelNew> _readSavedRequests() {
    try {
      final stored = _storage.read<List>(requestsStorageKey) ?? const [];
      return stored
          .map(NutritionModelNew.fromStoredMap)
          .whereType<NutritionModelNew>()
          .toList();
    } catch (error) {
      AppLogger.error('NutritionController.loadSavedRequests', error);
      return <NutritionModelNew>[];
    }
  }

  Future<bool> _persistSavedRequests(
    List<NutritionModelNew> requests,
  ) async {
    try {
      final entries = requests.map((request) => request.toMap()).toList();
      final override = writeOverride;
      if (override != null) {
        await override(requestsStorageKey, entries);
      } else {
        await _storage.write(requestsStorageKey, entries);
      }
      return true;
    } catch (error) {
      AppLogger.error('NutritionController.persistSavedRequests', error);
      return false;
    }
  }

  void _showNoImageSelected() {
    Get.snackbar(
      AppStrings.commonError,
      AppStrings.aiCaloriesNoImageSelected,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColor.red,
      colorText: AppColor.onPrimary,
      duration: const Duration(seconds: 4),
      isDismissible: true,
      shouldIconPulse: true,
      borderRadius: 15,
      dismissDirection: DismissDirection.horizontal,
      margin: const EdgeInsets.all(20),
      animationDuration: const Duration(seconds: 1),
      forwardAnimationCurve: Curves.easeOutBack,
      icon: Icon(Icons.error, color: AppColor.onPrimary, size: 30),
    );
  }

  void _showAnalysisFailed() {
    if (Get.context == null) {
      return;
    }
    Get.dialog(
      ErrorDialogNew(message: AppStrings.aiCaloriesAnalysisFailed),
    );
  }
}
