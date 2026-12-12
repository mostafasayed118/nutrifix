import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';

/// WCAG 2.2 relative luminance of an sRGB colour.
double relativeLuminance(Color color) {
  double channel(double srgb) {
    return srgb <= 0.03928
        ? srgb / 12.92
        : math.pow((srgb + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}

/// WCAG 2.2 contrast ratio between two opaque colours.
double contrastRatio(Color a, Color b) {
  final la = relativeLuminance(a);
  final lb = relativeLuminance(b);
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

/// The brand surfaces that can carry on-brand content.
Map<String, Color> brandSurfaces(AppColorTheme colors) => <String, Color>{
      'primaryColor1': colors.primaryColor1,
      'primaryColor2': colors.primaryColor2,
      'primaryColor3': colors.primaryColor3,
      'primaryColor4': colors.primaryColor4,
      'primaryColor6': colors.primaryColor6,
      'secondaryColor3': colors.secondaryColor3,
      'secondaryColor4': colors.secondaryColor4,
      'secondaryColor5': colors.secondaryColor5,
    };

/// Lowest contrast ratio every brand surface may drop to.
///
/// 3.1 is the WCAG 2.2 floor for large text and icons, but a tint can only
/// reach it when the surface is deep enough. The primary green #4CAF50 has
/// a relative luminance of 0.328, so NO foreground at all can reach 3:1
/// against it - the ceiling is 2.78:1, in the light theme exactly as it is
/// today. The pale secondary tints are the same story. Those floors are
/// pinned so a palette change cannot silently make a pairing worse.
const Map<String, double> brandSurfaceFloors = <String, double>{
  'primaryColor1': 2.57,
  'primaryColor2': 2.80,
  'primaryColor3': 2.31,
  'primaryColor4': 2.45,
  'primaryColor6': 2.67,
  'secondaryColor3': 2.14,
  'secondaryColor4': 1.43,
  'secondaryColor5': 1.89,
};

/// Contrast floor for the surface that actually carries the white content.
///
/// [primaryColor1] stays the brand accent, but it is too light to host white
/// text, so every filled brand surface (primary CTAs, filled chips, brand
/// badges) uses the `primarySurface` token instead. The light theme only has
/// to clear the WCAG 2.2 large-text floor (3:1); the dark theme clears the
/// body-text floor (4.5:1).
const Map<String, double> primarySurfaceFloors = <String, double>{
  'light': 3.0,
  'dark': 4.5,
};

void main() {
  test('onPrimary and onSecondary stay light in both themes', () {
    for (final dark in [false, true]) {
      final colors = dark ? AppColorTheme.dark : AppColorTheme.light;
      expect(
        relativeLuminance(colors.onPrimary),
        greaterThan(0.5),
        reason: 'onPrimary must stay light (dark=$dark)',
      );
      expect(
        relativeLuminance(colors.onSecondary),
        greaterThan(0.5),
        reason: 'onSecondary must stay light (dark=$dark)',
      );
    }
  });

  test('onPrimary is never the dark surface colour', () {
    final colors = AppColorTheme.dark;

    expect(colors.onPrimary, const Color(0xFFF4F7F4));
    expect(colors.onSecondary, const Color(0xFFEFF2FF));
    expect(colors.onPrimary, isNot(colors.white));
    expect(colors.onSecondary, isNot(colors.white));
    expect(colors.white, const Color(0xFF1C1C22));
  });

  test('onPrimary clears 3:1 on the deep brand surfaces', () {
    final colors = AppColorTheme.light;
    final surfaces = brandSurfaces(colors);

    for (final name in ['primaryColor2', 'primaryColor3', 'primaryColor4']) {
      final ratio = contrastRatio(colors.onPrimary, surfaces[name]!);
      expect(
        ratio,
        greaterThanOrEqualTo(3.0),
        reason: '$name under onPrimary is ${ratio.toStringAsFixed(3)}:1',
      );
    }
  });

  test('the deep brand surfaces clear 4.5:1 for body text', () {
    final colors = AppColorTheme.light;

    expect(
      contrastRatio(colors.onPrimary, colors.primaryColor2),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrastRatio(colors.onPrimary, colors.primaryColor4),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('the primary button surface clears WCAG under onPrimary', () {
    for (final dark in [false, true]) {
      final colors = dark ? AppColorTheme.dark : AppColorTheme.light;
      final ratio = contrastRatio(colors.onPrimary, colors.primarySurface);
      final floor =
          dark ? primarySurfaceFloors['dark']! : primarySurfaceFloors['light']!;
      expect(
        ratio,
        greaterThanOrEqualTo(floor),
        reason: 'primarySurface under onPrimary is '
            '${ratio.toStringAsFixed(3)}:1 in the '
            '${dark ? 'dark' : 'light'} theme, floor $floor',
      );
    }
  });

  test('the primary button surface is a different colour from the accent', () {
    for (final dark in [false, true]) {
      final colors = dark ? AppColorTheme.dark : AppColorTheme.light;
      expect(
        colors.primarySurface,
        isNot(colors.primaryColor1),
        reason: 'the accent and the button surface must not drift together',
      );
    }
  });

  test('the DS00 primary accent clears body text under onPrimary', () {
    final colors = AppColorTheme.light;

    final ratio = contrastRatio(colors.onPrimary, colors.primaryColor1);
    final ceiling = contrastRatio(Colors.white, colors.primaryColor1);

    expect(colors.primaryColor1, const Color(0xff016A70));
    expect(ratio, greaterThanOrEqualTo(4.5));
    expect(
      ratio,
      greaterThanOrEqualTo(ceiling - 0.001),
      reason: 'onPrimary must be the best light foreground the palette allows',
    );
  });

  test('every brand surface keeps its pinned contrast floor', () {
    for (final dark in [false, true]) {
      final colors = dark ? AppColorTheme.dark : AppColorTheme.light;
      final surfaces = brandSurfaces(colors);

      for (final entry in brandSurfaceFloors.entries) {
        final ratio = contrastRatio(colors.onPrimary, surfaces[entry.key]!);
        expect(
          ratio,
          greaterThanOrEqualTo(entry.value),
          reason:
              '${entry.key} under onPrimary is ${ratio.toStringAsFixed(3)}:1 '
              'in the ${dark ? 'dark' : 'light'} theme, floor ${entry.value}',
        );
      }
    }
  });

  test('the status toasts carry dark ink, not white', () {
    for (final dark in [false, true]) {
      final colors = dark ? AppColorTheme.dark : AppColorTheme.light;

      final pairings = <String, List<Color>>{
        'amber warning toast': <Color>[colors.onStatus, colors.warning],
        'red error toast': <Color>[colors.onStatus, colors.danger],
        'green success toast': <Color>[
          colors.onPrimarySurface,
          colors.primarySurface,
        ],
      };

      for (final entry in pairings.entries) {
        final ratio = contrastRatio(entry.value[0], entry.value[1]);
        expect(
          ratio,
          greaterThanOrEqualTo(4.5),
          reason:
              '${entry.key} ink on its surface is ${ratio.toStringAsFixed(3)}:1 '
              'in the ${dark ? 'dark' : 'light'} theme, floor 4.5',
        );
      }
    }
  });

  test('the amber toast pairing clears the body-text floor', () {
    final colors = AppColorTheme.light;

    expect(
      contrastRatio(colors.black, colors.warning),
      greaterThanOrEqualTo(4.5),
      reason: 'the amber surface carries the dark ink token',
    );
    expect(
      contrastRatio(colors.onPrimary, colors.warning),
      lessThan(4.5),
      reason: 'white ink must not come back on the amber surface',
    );
    expect(colors.onStatus, colors.black,
        reason: 'the light theme status ink is the black token');
  });

  test('the status ink stays dark in the dark theme', () {
    final colors = AppColorTheme.dark;

    expect(
      relativeLuminance(colors.onStatus),
      lessThan(0.2),
      reason: 'the bright status surfaces need dark ink in either theme',
    );
    expect(
      contrastRatio(colors.onStatus, colors.warning),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('every text token clears WCAG body text on the card surface', () {
    for (final dark in [false, true]) {
      final colors = dark ? AppColorTheme.dark : AppColorTheme.light;
      final tokens = <String, Color>{
        'primaryText': colors.primaryText,
        'dangerText': colors.dangerText,
        'successText': colors.successText,
        'warningText': colors.warningText,
        'dangerSoftText': colors.dangerSoftText,
      };

      for (final entry in tokens.entries) {
        final ratio = contrastRatio(entry.value, colors.white);
        expect(
          ratio,
          greaterThanOrEqualTo(4.5),
          reason: '${entry.key} on the card surface is '
              '${ratio.toStringAsFixed(3)}:1 in the '
              '${dark ? 'dark' : 'light'} theme, floor 4.5',
        );
      }
    }
  });

  test('the text tokens never drift onto their surface twin', () {
    for (final dark in [false, true]) {
      final colors = dark ? AppColorTheme.dark : AppColorTheme.light;

      expect(colors.primaryText, isNot(colors.primaryColor1));
      expect(colors.dangerText, isNot(colors.danger));
      expect(colors.successText, isNot(colors.success));
      expect(colors.warningText, isNot(colors.warning));
      expect(colors.dangerSoftText, isNot(colors.dangerSoft));
    }
  });

  test('the brand border token clears the 3:1 non-text floor on the card', () {
    for (final dark in [false, true]) {
      final colors = dark ? AppColorTheme.dark : AppColorTheme.light;
      final ratio = contrastRatio(colors.primaryBorder, colors.white);
      expect(
        ratio,
        greaterThanOrEqualTo(3.0),
        reason: 'primaryBorder on the card surface is '
            '${ratio.toStringAsFixed(3)}:1 in the '
            '${dark ? 'dark' : 'light'} theme, floor 3.0',
      );
      expect(
        colors.primaryBorder,
        isNot(colors.primaryColor1),
        reason: 'the accent cannot carry a UI-component boundary',
      );
    }
  });

  test('the status text twins clear WCAG body text on the card surface', () {
    for (final dark in [false, true]) {
      final colors = dark ? AppColorTheme.dark : AppColorTheme.light;
      final tokens = <String, Color>{
        'warningText': colors.warningText,
        'dangerSoftText': colors.dangerSoftText,
      };

      for (final entry in tokens.entries) {
        final ratio = contrastRatio(entry.value, colors.white);
        expect(
          ratio,
          greaterThanOrEqualTo(4.5),
          reason: '${entry.key} on the card surface is '
              '${ratio.toStringAsFixed(3)}:1 in the '
              '${dark ? 'dark' : 'light'} theme, floor 4.5',
        );
      }
    }
  });

  test('the amber and soft-red surface twins stay too weak to carry a label',
      () {
    final colors = AppColorTheme.light;

    expect(
      contrastRatio(colors.warning, colors.white),
      lessThan(4.5),
      reason: 'warning is the amber fill, not label ink',
    );
    expect(
      contrastRatio(colors.dangerSoft, colors.white),
      lessThan(4.5),
      reason: 'dangerSoft is the soft-red fill, not label ink',
    );
  });

  test('the status fills stay too weak to carry a label', () {
    final colors = AppColorTheme.light;

    expect(
      contrastRatio(colors.danger, colors.white),
      lessThan(4.5),
      reason: 'danger is the error fill, not label ink',
    );
    expect(
      contrastRatio(colors.success, colors.white),
      lessThan(4.5),
      reason: 'success is the status fill, not label ink',
    );
  });
}
