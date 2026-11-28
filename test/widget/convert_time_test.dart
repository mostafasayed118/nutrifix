import 'package:nutrifix/widget/convert_time.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('convertTime', () {
    test('pads a single digit with a leading zero', () {
      expect(convertTime('5'), '05');
    });

    test('leaves a two-digit value unchanged', () {
      expect(convertTime('12'), '12');
    });
  });
}
