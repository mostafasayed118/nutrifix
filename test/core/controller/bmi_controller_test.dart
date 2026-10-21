import 'package:fitness_workout_app_1/core/controller/bmi_controller.dart';
import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  BMIController controllerFor({required int weight, required double height}) {
    final controller = BMIController();
    controller.weight.value = weight;
    controller.height.value = height;
    controller.calculatorBMI();
    return controller;
  }

  test('calculates BMI 60.0 for 60 kg and 100 cm', () {
    final controller = controllerFor(weight: 60, height: 100);
    expect(controller.bmi.value, '60.0');
    expect(controller.tempBMI.value, 60.0);
    expect(controller.bmiStatus.value, 'Extremely OBESE');
  });

  test('maps underweight', () {
    final controller = controllerFor(weight: 50, height: 170);
    expect(controller.bmi.value, '17.3');
    expect(controller.bmiStatus.value, 'UnderWeight');
  });

  test('maps normal', () {
    final controller = controllerFor(weight: 70, height: 175);
    expect(controller.bmi.value, '22.9');
    expect(controller.bmiStatus.value, 'Normal');
  });

  test('maps overweight', () {
    final controller = controllerFor(weight: 80, height: 170);
    expect(controller.bmi.value, '27.7');
    expect(controller.bmiStatus.value, 'OverWeight');
  });

  test('maps obese', () {
    final controller = controllerFor(weight: 95, height: 170);
    expect(controller.bmi.value, '32.9');
    expect(controller.bmiStatus.value, 'OBESE');
  });

  test('maps extremely obese', () {
    final controller = controllerFor(weight: 120, height: 170);
    expect(controller.bmi.value, '41.5');
    expect(controller.bmiStatus.value, 'Extremely OBESE');
  });

  group('findStatus contiguous bands', () {
    final bands = {
      18.5: 'Normal',
      25.0: 'OverWeight',
      30.0: 'OBESE',
      34.9: 'OBESE',
      35.0: 'Extremely OBESE',
    };

    for (final entry in bands.entries) {
      test('${entry.key} maps to ${entry.value}', () {
        final controller = BMIController();
        controller.tempBMI.value = entry.key;
        controller.findStatus();
        expect(controller.bmiStatus.value, entry.value);
        expect(controller.bmiStatus.value, isNotEmpty);
      });
    }
  });

  group('the label ink stays hue-matched to the ring fill', () {
    final bands = <double, List<Color>>{
      17.0: <Color>[AppColor.warning, AppColor.warningText],
      22.0: <Color>[AppColor.success, AppColor.successText],
      27.0: <Color>[AppColor.dangerSoft, AppColor.dangerSoftText],
      32.0: <Color>[AppColor.red, AppColor.dangerText],
    };

    for (final entry in bands.entries) {
      test('BMI ${entry.key} pairs the fill with its text twin', () {
        final controller = BMIController();
        controller.tempBMI.value = entry.key;
        controller.findStatus();

        expect(controller.colorStattus.value, entry.value[0]);
        expect(controller.colorStattusText.value, entry.value[1]);
        expect(
          controller.colorStattusText.value,
          isNot(controller.colorStattus.value),
          reason: 'the label ink must not be the surface fill',
        );
      });
    }
  });
}
