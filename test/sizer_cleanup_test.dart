import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Sizer cleanup', () {
    test('no sizer import or Sizer wrapper in lib/', () {
      final bad = <String>[];
      for (final d in Directory('lib').listSync(recursive: true)) {
        if (d is File && d.path.endsWith('.dart')) {
          final src = d.readAsStringSync();
          if (src.contains('package:sizer') || src.contains('Sizer(')) {
            bad.add(d.path);
          }
        }
      }
      expect(bad, isEmpty);
    });

    test('no .sp usage in lib/', () {
      final re = RegExp(r'\.sp\b');
      final bad = <String>[];
      for (final d in Directory('lib').listSync(recursive: true)) {
        if (d is File &&
            d.path.endsWith('.dart') &&
            re.hasMatch(d.readAsStringSync())) {
          bad.add(d.path);
        }
      }
      expect(bad, isEmpty);
    });
  });
}
