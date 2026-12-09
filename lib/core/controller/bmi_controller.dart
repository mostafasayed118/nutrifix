import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrifix/core/settings/local_profile.dart';
import 'package:nutrifix/core/settings/locale_controller.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_logger.dart';

/// The BMI form values plus the result of the last calculation.
class BmiState {
  BmiState({
    required this.gender,
    this.weight = 60,
    this.age = 20,
    this.height = 100.0,
    this.bmi = '',
    this.tempBmi = 0.0,
    this.bmiStatus = '',
  });

  final String gender;
  final int weight;
  final int age;
  final double height;
  final String bmi;
  final double tempBmi;
  final String bmiStatus;

  /// The ring fill for the current band. Computed from [bmiStatus] on every
  /// read, so a palette flip recolours an already-calculated result instead
  /// of leaving colours captured at calculation time.
  Color statusColor(AppColorTheme colors) => switch (bmiStatus) {
        'UnderWeight' => colors.warning,
        'Normal' => colors.success,
        'OverWeight' => colors.dangerSoft,
        'OBESE' => colors.red,
        'Extremely OBESE' => colors.black,
        _ => colors.primaryColor1,
      };

  /// Text-safe twin of [statusColor]; the labels use ink that clears WCAG
  /// body text on the card.
  Color statusTextColor(AppColorTheme colors) => switch (bmiStatus) {
        'UnderWeight' => colors.warningText,
        'Normal' => colors.successText,
        'OverWeight' => colors.dangerSoftText,
        'OBESE' => colors.dangerText,
        'Extremely OBESE' => colors.black,
        _ => colors.primaryText,
      };

  BmiState copyWith({
    String? gender,
    int? weight,
    int? age,
    double? height,
    String? bmi,
    double? tempBmi,
    String? bmiStatus,
  }) {
    return BmiState(
      gender: gender ?? this.gender,
      weight: weight ?? this.weight,
      age: age ?? this.age,
      height: height ?? this.height,
      bmi: bmi ?? this.bmi,
      tempBmi: tempBmi ?? this.tempBmi,
      bmiStatus: bmiStatus ?? this.bmiStatus,
    );
  }
}

final NotifierProvider<BMIController, BmiState> bmiProvider =
    NotifierProvider<BMIController, BmiState>(BMIController.new);

class BMIController extends Notifier<BmiState> {
  @override
  BmiState build() => BmiState(gender: ref.read(appLocalizationsProvider).male);

  void genderHandle(String value) {
    state = state.copyWith(gender: value);
  }

  static const int minWeightKg = 10;
  static const int maxWeightKg = 400;
  static const int minAge = 1;
  static const int maxAge = 120;
  static const double minHeightCm = 50;
  static const double maxHeightCm = 300;

  void setWeight(int value) {
    state = state.copyWith(
      weight: value.clamp(minWeightKg, maxWeightKg),
    );
  }

  void incrementWeight() {
    setWeight(state.weight + 1);
  }

  void decrementWeight() {
    setWeight(state.weight - 1);
  }

  void setHeight(double value) {
    state = state.copyWith(
      height: value.clamp(minHeightCm, maxHeightCm).toDouble(),
    );
  }

  void incrementAge() {
    state = state.copyWith(age: (state.age + 1).clamp(minAge, maxAge));
  }

  void decrementAge() {
    state = state.copyWith(age: (state.age - 1).clamp(minAge, maxAge));
  }

  void calculatorBMI() {
    final double hMeter = state.height / 100;
    if (hMeter <= 0 || state.weight <= 0) {
      return;
    }
    final double raw = state.weight / (hMeter * hMeter);
    final String bmi = raw.toStringAsFixed(1);
    state = state.copyWith(bmi: bmi);
    findStatus(double.parse(bmi));
    // Persist so the Home hero shows this calculation after a restart
    // instead of silently falling back to the profile (or `--`).
    unawaited(_persistInputs());
  }

  Future<void> _persistInputs() async {
    try {
      await LocalProfile.merge(<String, dynamic>{
        'height': state.height,
        'weight': state.weight,
      });
    } catch (error) {
      AppLogger.error('BMIController.persistInputs', error);
    }
  }

  void findStatus(double tempBmi) {
    state = state.copyWith(
      tempBmi: tempBmi,
      bmiStatus: _labelFor(tempBmi),
    );
  }

  String _labelFor(double value) {
    if (value < 18.5) return 'UnderWeight';
    if (value < 25) return 'Normal';
    if (value < 30) return 'OverWeight';
    if (value < 35) return 'OBESE';
    return 'Extremely OBESE';
  }
}
