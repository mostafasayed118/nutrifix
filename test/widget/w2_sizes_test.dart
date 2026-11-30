import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('W2 isSmallScreen migration', () {
    test('grep guard: no width < 600 left in lib/ (except core breakpoint)',
        () {
      final hits = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .where((f) =>
              !f.path.endsWith('core/utils/responsive.dart') &&
              !f.path.endsWith('core\\utils\\responsive.dart'))
          .where((f) => f.readAsStringSync().contains('width < 600'));
      expect(hits.map((f) => f.path), isEmpty);
    });

    test('grep guard: WhatTrainRow width bug (90:90) gone', () {
      final src = File('lib/widget/what_train_row.dart').readAsStringSync();
      expect(src.contains('isSmallScreen ? 90 : 90'), isFalse);
    });
  });
}
