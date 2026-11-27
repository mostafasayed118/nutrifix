import 'package:fitness_workout_app_1/app/app_routes.dart';
import 'package:fitness_workout_app_1/river_calories/new/widgets/error_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/settings/ai_consent.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_logger.dart';
import '../../../core/utils/app_strings.dart';
import '../models/nutrition_model.dart';
import '../services/nutrition_ai_service.dart';

class NutritionControllerNew extends GetxController {
  static const String requestsStorageKey = 'nutritionRequests';

  /// Test seam for simulating storage write failures.
  @visibleForTesting
  static Future<void> Function(String key, Object value)? writeOverride;

  var isLoading = false.obs;
  var nutritionData = NutritionModelNew().obs;
  var savedRequests = <NutritionModelNew>[].obs;
  final ImagePicker _picker = ImagePicker();
  final GetStorage _storage = GetStorage();

  /// Bumped by [clearAccountState] so work that started before a logout cannot
  /// write its result into the next account.
  int _accountEpoch = 0;

  @override
  void onInit() {
    super.onInit();
    _loadSavedRequests();
  }

  // Capture image using camera
  Future<void> captureImage({int? navigatorId}) async {
    final ctx = Get.context;
    if (ctx == null || !await AiConsent.ensureAccepted(ctx)) return;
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
  Future<void> loadImage({int? navigatorId}) async {
    final ctx = Get.context;
    if (ctx == null || !await AiConsent.ensureAccepted(ctx)) return;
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
    if (isLoading.value) return;
    isLoading.value = true;
    final epoch = _accountEpoch;
    NutritionModelNew? parsed;
    try {
      final result = await NutritionAiService().getNutritionValues(file);
      if (epoch != _accountEpoch) {
        return;
      }
      parsed = NutritionModelNew.fromMap(result);
      nutritionData.value = parsed;
    } catch (e) {
      if (epoch != _accountEpoch) {
        return;
      }
      AppLogger.error('NutritionController.getNutritionValues', e);
    } finally {
      isLoading.value = false;
    }
    if (parsed != null && !parsed.isEmpty) {
      Get.toNamed(AppRoutes.nutritionView, id: navigatorId);
    } else {
      _showAnalysisFailed();
    }
  }

  // Save request
  Future<bool> saveRequest() async {
    final current = nutritionData.value;
    if (current.isEmpty) {
      return false;
    }
    final alreadySaved = savedRequests.any(
      (request) =>
          request.title == current.title &&
          request.description == current.description,
    );
    if (alreadySaved) {
      _showSuccess(AppStrings.aiCaloriesRequestSaved);
      return true;
    }
    final epoch = _accountEpoch;
    final original = savedRequests.toList();
    savedRequests.add(current);
    if (!await _persistSavedRequests()) {
      if (epoch != _accountEpoch) {
        return false;
      }
      savedRequests.assignAll(original);
      _storage.writeInMemory(
        requestsStorageKey,
        original.map((request) => request.toMap()).toList(),
      );
      _showFailure(AppStrings.aiSaveFailed);
      return false;
    }
    _showSuccess(AppStrings.aiCaloriesRequestSaved);
    return true;
  }

  // Delete request
  Future<bool> deleteRequest(int index) async {
    if (index < 0 || index >= savedRequests.length) {
      return false;
    }
    final epoch = _accountEpoch;
    final original = savedRequests.toList();
    savedRequests.removeAt(index);
    if (!await _persistSavedRequests()) {
      if (epoch != _accountEpoch) {
        return false;
      }
      savedRequests.assignAll(original);
      _storage.writeInMemory(
        requestsStorageKey,
        original.map((request) => request.toMap()).toList(),
      );
      _showFailure(AppStrings.aiDeleteFailed);
      return false;
    }
    _showSuccess(AppStrings.aiCaloriesRequestDeleted);
    return true;
  }

  /// Drops the in-memory account state after its storage was removed.
  void clearAccountState() {
    _accountEpoch++;
    savedRequests.clear();
    nutritionData.value = NutritionModelNew();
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

  void _loadSavedRequests() {
    try {
      final stored = _storage.read<List>(requestsStorageKey) ?? const [];
      savedRequests.assignAll(
        stored
            .map(NutritionModelNew.fromStoredMap)
            .whereType<NutritionModelNew>(),
      );
    } catch (error) {
      AppLogger.error('NutritionController.loadSavedRequests', error);
      savedRequests.clear();
    }
  }

  Future<bool> _persistSavedRequests() async {
    try {
      final requests = savedRequests.map((request) => request.toMap()).toList();
      final override = writeOverride;
      if (override != null) {
        await override(requestsStorageKey, requests);
      } else {
        await _storage.write(requestsStorageKey, requests);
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
