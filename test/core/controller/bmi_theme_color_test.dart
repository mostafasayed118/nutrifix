import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/controller/bmi_controller.dart';
import 'package:nutrifix/core/utils/app_colors.dart';

void main() {
  test('status colors follow a theme flip without recalculating', () {
    addTearDown(() => AppColor.isDark = false);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(bmiProvider.notifier);

    controller.findStatus(22.0);
    AppColor.isDark = false;
    final lightInk = container.read(bmiProvider).statusTextColor;
    final lightFill = container.read(bmiProvider).statusColor;

    AppColor.isDark = true;
    final darkInk = container.read(bmiProvider).statusTextColor;
    final darkFill = container.read(bmiProvider).statusColor;

    expect(darkInk, AppColor.successText);
    expect(darkInk, isNot(lightInk));
    // The ring fill is theme-invariant by design; only the ink flips.
    expect(darkFill, AppColor.success);
    expect(darkFill, lightFill);
  });
}
