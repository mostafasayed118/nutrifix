import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/main.dart';

import 'support/pump_app.dart';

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

  group('builder orientation wiring (C1)', () {
    testWidgets(
        'Responsive.of works inside MaterialApp.builder (no crash above)',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpApp(
        MaterialApp(
          builder: (context, child) {
            // Mirrors lib/main.dart builder: must not throw.
            final current = orientationsFor(
              isWeb: false,
              sizeClass: Responsive.of(context).sizeClass,
            );
            expect(current,
                [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
            return child ?? const SizedBox.shrink();
          },
          home: const SizedBox(),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
