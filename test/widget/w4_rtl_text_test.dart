import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('W4 RTL + text', () {
    test('grep guard: no TextScaler.linear(1.0) lock in lib/', () {
      final hits = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .where(
              (f) => f.readAsStringSync().contains('TextScaler.linear(1.0)'));
      expect(hits.map((f) => f.path), isEmpty);
    });
  });
}
