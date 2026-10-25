import 'package:fitness_workout_app_1/core/services/app_check_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  test('is unsupported on desktop test targets and does not throw', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;

    expect(AppCheckService.supported, isFalse);
    await expectLater(AppCheckService.activate(), completion(isFalse));
  });

  test('fails safe when activation cannot complete', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;

    expect(AppCheckService.supported, isTrue);
    await expectLater(AppCheckService.activate(), completion(isFalse));
  });
}
