import 'dart:io';

import 'package:fitness_workout_app_1/widget/normal_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('W1 overflow', () {
    testWidgets('NormalButton grows with text scale instead of clipping',
        (t) async {
      t.binding.window.physicalSizeTestValue = const Size(360, 800);
      t.binding.window.devicePixelRatioTestValue = 1.0;
      addTearDown(t.binding.window.clearAllTestValues);
      var tapped = false;
      await t.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
            child: Scaffold(
              body: NormalButton(
                textColor: Colors.white,
                text: 'Select',
                onPressed: () => tapped = true,
                backgroundColor: Colors.green,
                widthSize: 98,
                heightSize: 30,
                borderColor: Colors.green,
                fontSize: 13,
              ),
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull);
      // Double-scale bug: TextStyle.fontSize is currently 13 * 1.5 = 19.5,
      // rendered (scaled again) as ~29. Fixed must keep base 13.
      final textWidget = t.widget<Text>(find.text('Select'));
      expect(textWidget.style?.fontSize, 13);
      await t.tap(find.text('Select'));
      await t.pump();
      expect(tapped, isTrue);
    });

    test('grep guard: no media.width * 1.5 left in lib/', () {
      final hits = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .where((f) => f.readAsStringSync().contains('media.width * 1.5'));
      expect(hits, isEmpty);
    });
  });
}
