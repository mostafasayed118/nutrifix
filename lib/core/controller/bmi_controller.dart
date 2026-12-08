import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrifix/core/settings/local_profile.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/core/utils/app_strings.dart';

/// The BMI form values plus the result of the last calculation.
class BmiState {
  BmiState({
    String? gender,
    this.weight = 60,
    this.age = 20,
    this.height = 100.0,
    this.bmi = '',
    this.tempBmi = 0.0,
    this.bmiStatus = '',
  }) : gender = gender ?? AppStrings.male;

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
  Color get statusColor => switch (bmiStatus) {
        'UnderWeight' => AppColor.warning,
        'Normal' => AppColor.success,
        'OverWeight' => AppColor.dangerSoft,
        'OBESE' => AppColor.red,
        'Extremely OBESE' => AppColor.black,
        _ => AppColor.primaryColor1,
      };

  /// Text-safe twin of [statusColor]; the labels use ink that clears WCAG
  /// body text on the card.
  Color get statusTextColor => switch (bmiStatus) {
        'UnderWeight' => AppColor.warningText,
        'Normal' => AppColor.successText,
        'OverWeight' => AppColor.dangerSoftText,
        'OBESE' => AppColor.dangerText,
        'Extremely OBESE' => AppColor.black,
        _ => AppColor.primaryText,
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
  BmiState build() => BmiState();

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
    final StatusBand band = _bandFor(tempBmi);
    state = state.copyWith(
      tempBmi: tempBmi,
      bmiStatus: band.label,
    );
  }

  StatusBand _bandFor(double value) {
    if (value < 18.5) {
      return (
        label: 'UnderWeight',
        ring: AppColor.warning,
        ink: AppColor.warningText,
      );
    }
    if (value < 25) {
      return (
        label: 'Normal',
        ring: AppColor.success,
        ink: AppColor.successText,
      );
    }
    if (value < 30) {
      return (
        label: 'OverWeight',
        ring: AppColor.dangerSoft,
        ink: AppColor.dangerSoftText,
      );
    }
    if (value < 35) {
      return (label: 'OBESE', ring: AppColor.red, ink: AppColor.dangerText);
    }
    return (
      label: 'Extremely OBESE',
      ring: AppColor.black,
      ink: AppColor.black,
    );
  }
}

typedef StatusBand = ({String label, Color ring, Color ink});
