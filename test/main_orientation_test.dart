import 'package:fitness_workout_app_1/core/utils/responsive.dart';
import 'package:fitness_workout_app_1/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('orientationsFor', () {
    test('compact non-web stays portrait (phones)', () {
      expect(
        orientationsFor(isWeb: false, sizeClass: SizeClass.compact),
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown],
      );
    });

    test('medium allows landscape', () {
      expect(
        orientationsFor(isWeb: false, sizeClass: SizeClass.medium),
        contains(DeviceOrientation.landscapeLeft),
      );
    });

    test('web expanded allows landscape', () {
      expect(
        orientationsFor(isWeb: true, sizeClass: SizeClass.expanded),
        contains(DeviceOrientation.landscapeLeft),
      );
    });

    test('web compact also allows landscape (window may resize)', () {
      expect(
        orientationsFor(isWeb: true, sizeClass: SizeClass.compact),
        contains(DeviceOrientation.landscapeLeft),
      );
    });
  });
}
