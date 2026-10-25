import 'package:fitness_workout_app_1/core/settings/theme_controller.dart';
import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    ThemeController.resetForTest();
    AppColor.isDark = false;
  });

  tearDown(() {
    ThemeController.resetForTest();
    AppColor.isDark = false;
  });

  test('setDark flips the palette flag and the reactive flag', () async {
    final controller = ThemeController();

    expect(AppColor.isDark, isFalse);
    expect(controller.isDark.value, isFalse);

    await controller.setDark(true);

    expect(AppColor.isDark, isTrue);
    expect(controller.isDark.value, isTrue);

    await controller.setDark(false);

    expect(AppColor.isDark, isFalse);
    expect(controller.isDark.value, isFalse);
  });

  test('the persisted value round-trips through the in-memory fallback',
      () async {
    final first = ThemeController();
    await first.init();
    await first.setDark(true);

    final second = ThemeController();
    await second.init();

    expect(second.isDark.value, isTrue);
    expect(AppColor.isDark, isTrue);
  });

  test('a fresh controller starts in light mode', () async {
    final controller = ThemeController();
    await controller.init();

    expect(controller.isDark.value, isFalse);
    expect(AppColor.isDark, isFalse);
  });
}
