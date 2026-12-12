import 'package:nutrifix/core/auth/local_auth.dart';
import 'package:nutrifix/core/storage/drift_storage.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_repository.dart';
import 'package:nutrifix/view/sleep_tracker/models/sleep_alarm.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_alarm_repository.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_repository.dart';

class DashboardStats {
  const DashboardStats({
    required this.caloriesConsumed,
    required this.caloriesGoal,
    required this.caloriesRemaining,
    required this.workoutsToday,
    required this.workoutsDone,
    required this.bmi,
    required this.nextAlarmLabel,
    required this.displayName,
  });

  final int caloriesConsumed;
  final int caloriesGoal;
  final int caloriesRemaining;
  final int workoutsToday;
  final int workoutsDone;
  final double? bmi;
  final String nextAlarmLabel;
  final String displayName;

  factory DashboardStats.load({
    required MealScheduleRepository meals,
    required WorkoutScheduleRepository workouts,
    required SleepAlarmRepository alarms,
    int caloriesGoal = 2000,
    AppLocalizations? l10n,
  }) {
    final strings = l10n ?? AppLocalizationsEn();
    var caloriesConsumed = 0;
    var workoutsToday = 0;
    var workoutsDone = 0;
    var nextAlarmLabel = strings.noAlarm;
    var displayName = strings.commonGuest;
    double? bmi;
    try {
      final now = DateTime.now();
      for (final meal in meals.byDate(now)) {
        caloriesConsumed += meal.calories;
      }
      final todayWorkouts = workouts.byDate(now);
      workoutsToday = todayWorkouts.length;
      workoutsDone = todayWorkouts.where((workout) => workout.done).length;
      nextAlarmLabel = _nextAlarmLabel(alarms.alarms, now, l10n: strings);
      final profile = _readProfile();
      displayName = displayNameFor(
        fullName: profile['fullName']?.toString(),
        email: LocalAuth.currentEmail,
        l10n: strings,
      );
      bmi = bmiFor(_toNum(profile['height']), _toNum(profile['weight']));
    } catch (error) {
      AppLogger.error('DashboardStats.load', error);
    }
    return DashboardStats(
      caloriesConsumed: caloriesConsumed,
      caloriesGoal: caloriesGoal,
      caloriesRemaining: remaining(caloriesConsumed, caloriesGoal),
      workoutsToday: workoutsToday,
      workoutsDone: workoutsDone,
      bmi: bmi,
      nextAlarmLabel: nextAlarmLabel,
      displayName: displayName,
    );
  }

  static Future<DashboardStats> loadAsync({
    required MealScheduleRepository meals,
    required WorkoutScheduleRepository workouts,
    required SleepAlarmRepository alarms,
    int caloriesGoal = 2000,
    AppLocalizations? l10n,
  }) async {
    try {
      await Future.wait([
        workouts.load(),
        meals.load(),
        alarms.load(),
      ]);
    } catch (error) {
      AppLogger.error('DashboardStats.loadAsync', error);
    }
    return DashboardStats.load(
      meals: meals,
      workouts: workouts,
      alarms: alarms,
      caloriesGoal: caloriesGoal,
      l10n: l10n,
    );
  }

  static double? bmiFor(num? heightCm, num? weightKg) {
    if (heightCm == null || weightKg == null) {
      return null;
    }
    final heightM = heightCm / 100;
    if (heightM <= 0 || weightKg <= 0) {
      return null;
    }
    final value = weightKg / (heightM * heightM);
    if (value.isNaN || value.isInfinite) {
      return null;
    }
    return double.parse(value.toStringAsFixed(1));
  }

  /// The BMI the dashboard can honestly show: a value calculated in this
  /// session if one exists, otherwise the value derived from the saved profile.
  static double? resolvedBmi({String? sessionBmi, double? profileBmi}) {
    return double.tryParse(sessionBmi ?? '') ?? profileBmi;
  }

  static int remaining(int consumed, int goal) {
    final left = goal - consumed;
    return left < 0 ? 0 : left;
  }

  static String displayNameFor(
      {String? fullName, String? email, AppLocalizations? l10n}) {
    final name = fullName?.trim() ?? '';
    if (name.isNotEmpty) {
      return name;
    }
    final address = email?.trim() ?? '';
    if (address.contains('@')) {
      final prefix = address.split('@').first.trim();
      if (prefix.isNotEmpty) {
        return prefix;
      }
    }
    return (l10n ?? AppLocalizationsEn()).commonGuest;
  }

  static Map<String, dynamic> _readProfile() {
    try {
      final stored = DriftStorage.forApp().read('localProfile');
      if (stored is Map) {
        return Map<String, dynamic>.from(stored);
      }
    } catch (error) {
      AppLogger.error('DashboardStats._readProfile', error);
    }
    return const {};
  }

  static num? _toNum(dynamic value) {
    if (value is num) {
      return value;
    }
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty) {
      return null;
    }
    final match = RegExp(r'-?\d+(?:\.\d+)?').firstMatch(text);
    return match == null ? null : num.tryParse(match.group(0)!);
  }

  static String _nextAlarmLabel(Iterable<SleepAlarm> alarms, DateTime now,
      {AppLocalizations? l10n}) {
    final today = now.weekday;
    final nowMinutes = now.hour * 60 + now.minute;
    int? nearest;
    for (final alarm in alarms) {
      if (!alarm.enabled) {
        continue;
      }
      final days = alarm.days;
      if (days.isNotEmpty && days.length != 7 && !days.contains(today)) {
        continue;
      }
      final bed = alarm.bedHour * 60 + alarm.bedMinute;
      final wake = alarm.wakeHour * 60 + alarm.wakeMinute;
      for (final minutes in [bed, wake]) {
        if (minutes >= nowMinutes && (nearest == null || minutes < nearest)) {
          nearest = minutes;
        }
      }
    }
    if (nearest == null) {
      return (l10n ?? AppLocalizationsEn()).noAlarm;
    }
    return formatAlarmTime(nearest ~/ 60, nearest % 60);
  }
}
