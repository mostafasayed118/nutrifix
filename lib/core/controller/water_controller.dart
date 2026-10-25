import 'dart:async';

import 'package:fitness_workout_app_1/core/utils/app_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class WaterController extends GetxController {
  static const int glassMl = 250;
  static const int dailyGoalMl = 2000;

  RxInt waterIntake = 0.obs;
  bool _storageReady = false;
  String? _loadedDate;
  String? _dateOverride;

  int get totalMl {
    _ensureToday();
    return waterIntake.value * glassMl;
  }

  double get progress {
    _ensureToday();
    return (totalMl / dailyGoalMl).clamp(0.0, 1.0);
  }

  String get litersText {
    _ensureToday();
    return '${(totalMl / 1000).toStringAsFixed(1)} Liters';
  }

  String get _todayKey {
    final override = _dateOverride;
    if (override != null) {
      return 'water_$override';
    }
    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    return 'water_${now.year}-$month-$day';
  }

  @visibleForTesting
  void debugSetDate(String date) {
    _dateOverride = date;
  }

  @override
  void onInit() {
    super.onInit();
    _loadToday();
  }

  Future<void> _loadToday() async {
    try {
      _storageReady = await GetStorage().initStorage;
      if (!_storageReady) {
        return;
      }
      final today = _todayKey;
      _loadedDate = today;
      final stored = GetStorage().read(today);
      if (stored is int && stored > waterIntake.value) {
        waterIntake.value = stored;
      }
      if (waterIntake.value > 0) {
        _saveToday();
      }
    } catch (error) {
      _storageReady = false;
      AppLogger.error('WaterController._loadToday', error);
    }
  }

  void _ensureToday() {
    final today = _todayKey;
    if (_loadedDate == today) {
      return;
    }
    final hadDate = _loadedDate != null;
    _loadedDate = today;
    if (hadDate) {
      waterIntake.value = 0;
      _saveToday();
    }
  }

  void incrementWaterIntake() {
    _ensureToday();
    waterIntake.value++;
    _saveToday();
  }

  void decrementWaterIntake() {
    _ensureToday();
    if (waterIntake.value > 0) {
      waterIntake.value--;
      _saveToday();
    }
  }

  void addMilliliters(int ml) {
    _ensureToday();
    if (ml <= 0) {
      return;
    }
    waterIntake.value += (ml / glassMl).ceil();
    _saveToday();
  }

  void resetToday() {
    _ensureToday();
    waterIntake.value = 0;
    _saveToday();
  }

  void _saveToday() {
    if (!_storageReady) {
      return;
    }
    final key = _todayKey;
    unawaited(_writeToday(key, waterIntake.value));
  }

  Future<void> _writeToday(String key, int value) async {
    try {
      await GetStorage().write(key, value);
    } catch (error) {
      AppLogger.error('WaterController._saveToday', error);
    }
  }
}
