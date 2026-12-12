import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/controller/bmi_controller.dart';
import 'package:nutrifix/core/settings/local_profile.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/utils/app_colors.dart';

import '../../support/temp_storage.dart';

void main() {
  setUpAll(() async {
    await initIsolatedAppStorage('bmi_controller');
  });

  setUp(() async {
    await AppStorage().erase();
  });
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

  test('inputs are clamped to sane ranges', () {
    final container = testContainer();
    final controller = container.read(bmiProvider.notifier);

    controller.setWeight(0);
    expect(container.read(bmiProvider).weight, 10);
    controller.setWeight(9999);
    expect(container.read(bmiProvider).weight, 400);
    controller.setWeight(10);
    controller.decrementWeight();
    expect(container.read(bmiProvider).weight, 10);

    controller.setHeight(0);
    expect(container.read(bmiProvider).height, 50.0);
    controller.setHeight(9999);
    expect(container.read(bmiProvider).height, 300.0);

    for (var i = 0; i < 30; i++) {
      controller.decrementAge();
    }
    expect(container.read(bmiProvider).age, 1);
  });

  test('calculating persists height and weight to the local profile', () {
    final container = testContainer();
    final controller = container.read(bmiProvider.notifier);
    controller
      ..setWeight(70)
      ..setHeight(175.0)
      ..calculatorBMI();

    expect(LocalProfile.read()['weight'], '70');
    expect(LocalProfile.read()['height'], '175.0');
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
      17.0: <Color>[
        AppColorTheme.light.warning,
        AppColorTheme.light.warningText
      ],
      22.0: <Color>[
        AppColorTheme.light.success,
        AppColorTheme.light.successText
      ],
      27.0: <Color>[
        AppColorTheme.light.dangerSoft,
        AppColorTheme.light.dangerSoftText
      ],
      32.0: <Color>[AppColorTheme.light.red, AppColorTheme.light.dangerText],
    };

    for (final entry in bands.entries) {
      test('BMI ${entry.key} pairs the fill with its text twin', () {
        final container = testContainer();
        final controller = container.read(bmiProvider.notifier);
        controller.findStatus(entry.key);
        final state = container.read(bmiProvider);

        expect(state.statusColor(AppColorTheme.light), entry.value[0]);
        expect(state.statusTextColor(AppColorTheme.light), entry.value[1]);
        expect(
          state.statusTextColor(AppColorTheme.light),
          isNot(state.statusColor(AppColorTheme.light)),
          reason: 'the label ink must not be the surface fill',
        );
      });
    }
  });
}
