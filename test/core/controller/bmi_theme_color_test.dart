import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/controller/bmi_controller.dart';
import 'package:nutrifix/core/utils/app_colors.dart';

void main() {
  test('status colors follow a theme flip without recalculating', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(bmiProvider.notifier);

    controller.findStatus(22.0);
    final state = container.read(bmiProvider);
    final lightInk = state.statusTextColor(AppColorTheme.light);
    final lightFill = state.statusColor(AppColorTheme.light);

    final darkInk = state.statusTextColor(AppColorTheme.dark);
    final darkFill = state.statusColor(AppColorTheme.dark);

    expect(darkInk, AppColorTheme.dark.successText);
    expect(lightInk, AppColorTheme.light.successText);
    expect(darkInk, isNot(lightInk));
    // The ring fill is theme-invariant by design; only the ink flips.
    expect(darkFill, AppColorTheme.dark.success);
    expect(darkFill, lightFill);
  });
}
