import 'dart:io';

import 'package:fitness_workout_app_1/widget/exercises_set_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('W4 RTL + text', () {
    test('grep guard: no TextScaler.linear(1.0) lock in lib/', () {
      final hits = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .where((f) => f.readAsStringSync().contains('TextScaler.linear(1.0)'));
      expect(hits.map((f) => f.path), isEmpty);
    });

    testWidgets('RTL Arabic at 360x800 @1.5 has no overflow', (t) async {
      t.binding.window.physicalSizeTestValue = const Size(360, 800);
      t.binding.window.devicePixelRatioTestValue = 1.0;
      addTearDown(t.binding.window.clearAllTestValues);
      await t.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(1.5)),
              child: Scaffold(
                body: ExercisesSetSection(
                  sObj: {'name': 'مجموعة تمرين طويلة', 'set': []},
                  onPressed: _noop,
                ),
              ),
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull);
    });
  });
}

Widget _noop(Map obj) => const SizedBox();
