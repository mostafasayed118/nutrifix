import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/utils/app_logger.dart';

/// Supplies the local civil date used for the daily bucket. Tests override it
/// to walk across midnight without waiting for one.
final Provider<DateTime Function()> waterNowProvider =
    Provider<DateTime Function()>((ref) => DateTime.now);

class WaterState {
  const WaterState({required this.glasses, required this.date});

  final int glasses;

  /// The `water_YYYY-MM-DD` bucket this count belongs to.
  final String date;

  WaterState copyWith({int? glasses, String? date}) {
    return WaterState(
      glasses: glasses ?? this.glasses,
      date: date ?? this.date,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WaterState && other.glasses == glasses && other.date == date;

  @override
  int get hashCode => Object.hash(glasses, date);
}

final NotifierProvider<WaterController, WaterState> waterProvider =
    NotifierProvider<WaterController, WaterState>(WaterController.new);

class WaterController extends Notifier<WaterState> {
  static const int glassMl = 250;
  static const int dailyGoalMl = 2000;

  bool _storageReady = false;

  @override
  WaterState build() {
    _storageReady = false;
    unawaited(_loadToday());
    return WaterState(glasses: 0, date: _todayKey);
  }

  String get _todayKey {
    final DateTime now = ref.read(waterNowProvider)();
    final String month = now.month.toString().padLeft(2, '0');
    final String day = now.day.toString().padLeft(2, '0');
    return 'water_${now.year}-$month-$day';
  }

  /// Glasses counted for the current civil day; a stale bucket reads as zero
  /// before the next write rolls it over.
  int get waterIntake => _glassesToday;

  int get totalMl => _glassesToday * glassMl;

  double get progress => (totalMl / dailyGoalMl).clamp(0.0, 1.0);

  String get litersText => '${(totalMl / 1000).toStringAsFixed(1)} Liters';

  /// The intake in liters for the localized `waterLiters` template.
  double get litersValue => totalMl / 1000;

  /// The daily goal in liters for the localized goal templates.
  double get goalLitersValue => dailyGoalMl / 1000;

  int get _glassesToday => state.date == _todayKey ? state.glasses : 0;

  Future<void> _loadToday() async {
    try {
      _storageReady = await ref.read(storageProvider).ensureReady();
      if (!_storageReady || !ref.mounted) {
        return;
      }
      final String today = _todayKey;
      final int current = _glassesToday;
      final dynamic stored = ref.read(storageProvider).read(today);
      if (!ref.mounted) {
        return;
      }
      if (stored is int && stored > current) {
        state = WaterState(glasses: stored, date: today);
      } else {
        state = state.copyWith(date: today);
      }
      if (state.glasses > 0) {
        _saveToday();
      }
    } catch (error) {
      _storageReady = false;
      AppLogger.error('WaterController._loadToday', error);
    }
  }

  void _syncDay() {
    final String today = _todayKey;
    if (state.date == today) {
      return;
    }
    state = WaterState(glasses: 0, date: today);
    _saveToday();
  }

  void incrementWaterIntake() {
    _syncDay();
    state = state.copyWith(glasses: state.glasses + 1);
    _saveToday();
  }

  void decrementWaterIntake() {
    _syncDay();
    if (state.glasses > 0) {
      state = state.copyWith(glasses: state.glasses - 1);
      _saveToday();
    }
  }

  void addMilliliters(int ml) {
    _syncDay();
    if (ml <= 0) {
      return;
    }
    state = state.copyWith(glasses: state.glasses + (ml / glassMl).ceil());
    _saveToday();
  }

  void setWaterIntake(int glasses) {
    _syncDay();
    state = state.copyWith(glasses: glasses < 0 ? 0 : glasses);
    _saveToday();
  }

  void resetToday() {
    _syncDay();
    state = state.copyWith(glasses: 0);
    _saveToday();
  }

  void _saveToday() {
    if (!_storageReady) {
      return;
    }
    unawaited(_writeToday(state.date, state.glasses));
  }

  Future<void> _writeToday(String key, int value) async {
    try {
      await ref.read(storageProvider).write(key, value);
    } catch (error) {
      AppLogger.error('WaterController._saveToday', error);
    }
  }
}
