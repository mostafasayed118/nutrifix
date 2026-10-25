import 'package:fitness_workout_app_1/core/controller/water_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../support/temp_storage.dart';

void main() {
  setUpAll(() async {
    await initIsolatedGetStorage('water_controller');
  });

  setUp(() async {
    await GetStorage().erase();
  });

  tearDown(() async {
    Get.reset();
    await GetStorage().erase();
  });

  test('starts at zero', () {
    final controller = WaterController();
    expect(controller.waterIntake.value, 0);
  });

  test('increments by one', () {
    final controller = WaterController();
    controller.incrementWaterIntake();
    expect(controller.waterIntake.value, 1);
  });

  test('decrement at zero stays zero', () {
    final controller = WaterController();
    controller.decrementWaterIntake();
    expect(controller.waterIntake.value, 0);
  });

  test('increments twice then decrements to one', () {
    final controller = WaterController();
    controller.incrementWaterIntake();
    controller.incrementWaterIntake();
    controller.decrementWaterIntake();
    expect(controller.waterIntake.value, 1);
  });

  test('two increments reflect total, text and progress', () {
    final controller = WaterController();
    controller.incrementWaterIntake();
    controller.incrementWaterIntake();
    expect(controller.totalMl, 500);
    expect(controller.litersText, '0.5 Liters');
    expect(controller.progress, 0.25);
  });

  test('addMilliliters rounds up to whole glasses', () {
    final controller = WaterController();
    controller.addMilliliters(600);
    expect(controller.waterIntake.value, 3);
    expect(controller.totalMl, 750);
  });

  test('addMilliliters never loses a partial glass', () {
    final controller = WaterController();
    controller.addMilliliters(1200);
    expect(controller.waterIntake.value, 5);
    expect(controller.litersText, '1.3 Liters');
  });

  test('addMilliliters below one glass adds one glass', () {
    final controller = WaterController();
    controller.addMilliliters(100);
    expect(controller.waterIntake.value, 1);
  });

  test('decrement never goes below zero', () {
    final controller = WaterController();
    controller.incrementWaterIntake();
    controller.decrementWaterIntake();
    controller.decrementWaterIntake();
    expect(controller.waterIntake.value, 0);
  });

  test('resetToday clears intake', () {
    final controller = WaterController();
    controller.incrementWaterIntake();
    controller.incrementWaterIntake();
    controller.resetToday();
    expect(controller.waterIntake.value, 0);
    expect(controller.litersText, '0.0 Liters');
  });

  test('a new local date clears the previous day', () {
    final controller = WaterController();
    controller.debugSetDate('2026-01-01');
    controller.incrementWaterIntake();
    controller.addMilliliters(600);
    expect(controller.waterIntake.value, 4);

    controller.debugSetDate('2026-01-02');
    expect(controller.totalMl, 0);
    expect(controller.waterIntake.value, 0);
    expect(controller.litersText, '0.0 Liters');
  });

  test('a tap before the async load keeps the stored count', () async {
    const key = 'water_2026-03-03';
    await GetStorage().write(key, 5);

    final controller = WaterController();
    controller.debugSetDate('2026-03-03');
    Get.put(controller);
    controller.incrementWaterIntake();
    await Future<void>.delayed(Duration.zero);

    expect(controller.waterIntake.value, 5);
    expect(GetStorage().read(key), 5);
  });
}
