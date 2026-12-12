import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/utils/app_assets.dart';

void main() {
  test('onboarding4 points at its own asset', () {
    expect(AppAssets.onboarding4, endsWith('on_4.png'));
  });
}
