import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('onboarding4 points at its own asset', () {
    expect(AppAssets.onboarding4, endsWith('on_4.png'));
  });
}
