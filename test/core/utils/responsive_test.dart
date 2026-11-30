import 'package:nutrifix/core/utils/responsive.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('sizeClassForWidth', () {
    test('compact below 600',
        () => expect(sizeClassForWidth(360), SizeClass.compact));
    test('medium at 600 and 1023', () {
      expect(sizeClassForWidth(600), SizeClass.medium);
      expect(sizeClassForWidth(1023), SizeClass.medium);
    });
    test('expanded at 1024',
        () => expect(sizeClassForWidth(1024), SizeClass.expanded));
  });

  group('Responsive', () {
    test('resolveFontSize clamps to 0.85-1.3 (16 @2.0 => 20.8)', () {
      expect(
        const Responsive(width: 360, height: 800, textScale: 2.0)
            .resolveFontSize(16),
        20.8,
      );
      expect(
        const Responsive(width: 360, height: 800, textScale: 0.5)
            .resolveFontSize(16),
        13.6,
      );
    });

    test('contentMaxWidth 720 medium / 960 expanded', () {
      expect(
        const Responsive(width: 800, height: 1280, textScale: 1.0)
            .contentMaxWidth,
        720,
      );
      expect(
        const Responsive(width: 1280, height: 800, textScale: 1.0)
            .contentMaxWidth,
        960,
      );
    });

    test('orientation flags', () {
      const portrait = Responsive(width: 360, height: 800, textScale: 1.0);
      expect(portrait.isPortrait, isTrue);
      expect(portrait.isLandscape, isFalse);
      const landscape = Responsive(width: 1280, height: 800, textScale: 1.0);
      expect(landscape.isLandscape, isTrue);
      expect(landscape.isExpanded, isTrue);
    });
  });
}
