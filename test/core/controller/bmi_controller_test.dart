import 'package:nutrifix/core/controller/bmi_controller.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  ProviderContainer testContainer() {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    return container;
  }

  BmiState stateFor({required int weight, required double height}) {
    final container = testContainer();
    final controller = container.read(bmiProvider.notifier);
    controller.setWeight(weight);
    controller.setHeight(height);
    controller.calculatorBMI();
    return container.read(bmiProvider);
  }

  test('calculates BMI 60.0 for 60 kg and 100 cm', () {
    final state = stateFor(weight: 60, height: 100);
    expect(state.bmi, '60.0');
    expect(state.tempBmi, 60.0);
    expect(state.bmiStatus, 'Extremely OBESE');
  });

  test('maps underweight', () {
    final state = stateFor(weight: 50, height: 170);
    expect(state.bmi, '17.3');
    expect(state.bmiStatus, 'UnderWeight');
  });

  test('maps normal', () {
    final state = stateFor(weight: 70, height: 175);
    expect(state.bmi, '22.9');
    expect(state.bmiStatus, 'Normal');
  });

  test('maps overweight', () {
    final state = stateFor(weight: 80, height: 170);
    expect(state.bmi, '27.7');
    expect(state.bmiStatus, 'OverWeight');
  });

  test('maps obese', () {
    final state = stateFor(weight: 95, height: 170);
    expect(state.bmi, '32.9');
    expect(state.bmiStatus, 'OBESE');
  });

  test('maps extremely obese', () {
    final state = stateFor(weight: 120, height: 170);
    expect(state.bmi, '41.5');
    expect(state.bmiStatus, 'Extremely OBESE');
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
        final container = testContainer();
        final controller = container.read(bmiProvider.notifier);
        controller.findStatus(entry.key);
        final state = container.read(bmiProvider);
        expect(state.bmiStatus, entry.value);
        expect(state.bmiStatus, isNotEmpty);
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
        final container = testContainer();
        final controller = container.read(bmiProvider.notifier);
        controller.findStatus(entry.key);
        final state = container.read(bmiProvider);

        expect(state.statusColor, entry.value[0]);
        expect(state.statusTextColor, entry.value[1]);
        expect(
          state.statusTextColor,
          isNot(state.statusColor),
          reason: 'the label ink must not be the surface fill',
        );
      });
    }
  });
}
