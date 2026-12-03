import 'package:nutrifix/core/controller/water_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/storage/app_storage.dart';

import '../../support/temp_storage.dart';

void main() {
  setUpAll(() async {
    await initIsolatedAppStorage('water_controller');
  });

  setUp(() async {
    await AppStorage().erase();
  });

  tearDown(() async {
    await AppStorage().erase();
  });

  ProviderContainer containerFor({DateTime Function()? now}) {
    final container = ProviderContainer(
      overrides: [
        if (now != null) waterNowProvider.overrideWithValue(now),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  WaterController controllerFor({DateTime Function()? now}) =>
      containerFor(now: now).read(waterProvider.notifier);

  test('starts at zero', () {
    final controller = controllerFor();
    expect(controller.waterIntake, 0);
  });

  test('increments by one', () {
    final controller = controllerFor();
    controller.incrementWaterIntake();
    expect(controller.waterIntake, 1);
  });

  test('decrement at zero stays zero', () {
    final controller = controllerFor();
    controller.decrementWaterIntake();
    expect(controller.waterIntake, 0);
  });

  test('increments twice then decrements to one', () {
    final controller = controllerFor();
    controller.incrementWaterIntake();
    controller.incrementWaterIntake();
    controller.decrementWaterIntake();
    expect(controller.waterIntake, 1);
  });

  test('two increments reflect total, text and progress', () {
    final controller = controllerFor();
    controller.incrementWaterIntake();
    controller.incrementWaterIntake();
    expect(controller.totalMl, 500);
    expect(controller.litersText, '0.5 Liters');
    expect(controller.progress, 0.25);
  });

  test('addMilliliters rounds up to whole glasses', () {
    final controller = controllerFor();
    controller.addMilliliters(600);
    expect(controller.waterIntake, 3);
    expect(controller.totalMl, 750);
  });

  test('addMilliliters never loses a partial glass', () {
    final controller = controllerFor();
    controller.addMilliliters(1200);
    expect(controller.waterIntake, 5);
    expect(controller.litersText, '1.3 Liters');
  });

  test('addMilliliters below one glass adds one glass', () {
    final controller = controllerFor();
    controller.addMilliliters(100);
    expect(controller.waterIntake, 1);
  });

  test('decrement never goes below zero', () {
    final controller = controllerFor();
    controller.incrementWaterIntake();
    controller.decrementWaterIntake();
    controller.decrementWaterIntake();
    expect(controller.waterIntake, 0);
  });

  test('resetToday clears intake', () {
    final controller = controllerFor();
    controller.incrementWaterIntake();
    controller.incrementWaterIntake();
    controller.resetToday();
    expect(controller.waterIntake, 0);
    expect(controller.litersText, '0.0 Liters');
  });

  test('a new local date clears the previous day', () {
    DateTime now = DateTime(2026, 1, 1);
    final container = containerFor(now: () => now);
    final controller = container.read(waterProvider.notifier);
    controller.incrementWaterIntake();
    controller.addMilliliters(600);
    expect(controller.waterIntake, 4);

    now = DateTime(2026, 1, 2);
    expect(controller.totalMl, 0);
    expect(controller.waterIntake, 0);
    expect(controller.litersText, '0.0 Liters');
  });

  test('a tap before the async load keeps the stored count', () async {
    const key = 'water_2026-03-03';
    await AppStorage().write(key, 5);

    final container = containerFor(now: () => DateTime(2026, 3, 3));
    final controller = container.read(waterProvider.notifier);
    controller.incrementWaterIntake();
    await Future<void>.delayed(Duration.zero);

    expect(controller.waterIntake, 5);
    expect(AppStorage().read(key), 5);
  });
}
