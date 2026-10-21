import 'dart:math' as math;

import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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
Map<String, Color> brandSurfaces() => <String, Color>{
      'primaryColor1': AppColor.primaryColor1,
      'primaryColor2': AppColor.primaryColor2,
      'primaryColor3': AppColor.primaryColor3,
      'primaryColor4': AppColor.primaryColor4,
      'primaryColor6': AppColor.primaryColor6,
      'secondaryColor3': AppColor.secondaryColor3,
      'secondaryColor4': AppColor.secondaryColor4,
      'secondaryColor5': AppColor.secondaryColor5,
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
/// badges) uses [AppColor.primarySurface] instead. The light theme only has
/// to clear the WCAG 2.2 large-text floor (3:1); the dark theme clears the
/// body-text floor (4.5:1).
const Map<String, double> primarySurfaceFloors = <String, double>{
  'light': 3.0,
  'dark': 4.5,
};

void main() {
  tearDown(() => AppColor.isDark = false);

  test('onPrimary and onSecondary stay light in both themes', () {
    for (final dark in [false, true]) {
      AppColor.isDark = dark;
      expect(
        relativeLuminance(AppColor.onPrimary),
        greaterThan(0.5),
        reason: 'onPrimary must stay light (dark=$dark)',
      );
      expect(
        relativeLuminance(AppColor.onSecondary),
        greaterThan(0.5),
        reason: 'onSecondary must stay light (dark=$dark)',
      );
    }
  });

  test('onPrimary is never the dark surface colour', () {
    AppColor.isDark = true;

    expect(AppColor.onPrimary, const Color(0xFFF4F7F4));
    expect(AppColor.onSecondary, const Color(0xFFEFF2FF));
    expect(AppColor.onPrimary, isNot(AppColor.white));
    expect(AppColor.onSecondary, isNot(AppColor.white));
    expect(AppColor.white, const Color(0xFF1C1C22));
  });

  test('onPrimary clears 3:1 on the deep brand surfaces', () {
    AppColor.isDark = false;
    final surfaces = brandSurfaces();

    for (final name in ['primaryColor2', 'primaryColor3', 'primaryColor4']) {
      final ratio = contrastRatio(AppColor.onPrimary, surfaces[name]!);
      expect(
        ratio,
        greaterThanOrEqualTo(3.0),
        reason: '$name under onPrimary is ${ratio.toStringAsFixed(3)}:1',
      );
    }
  });

  test('the deep brand surfaces clear 4.5:1 for body text', () {
    AppColor.isDark = false;

    expect(
      contrastRatio(AppColor.onPrimary, AppColor.primaryColor2),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrastRatio(AppColor.onPrimary, AppColor.primaryColor4),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('the primary button surface clears WCAG under onPrimary', () {
    for (final dark in [false, true]) {
      AppColor.isDark = dark;
      final ratio = contrastRatio(AppColor.onPrimary, AppColor.primarySurface);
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
      AppColor.isDark = dark;
      expect(
        AppColor.primarySurface,
        isNot(AppColor.primaryColor1),
        reason: 'the accent and the button surface must not drift together',
      );
    }
  });

  test('the original brand green stays the documented baseline', () {
    AppColor.isDark = false;

    final ratio = contrastRatio(AppColor.onPrimary, AppColor.primaryColor1);
    final ceiling = contrastRatio(Colors.white, AppColor.primaryColor1);

    expect(ceiling, lessThan(3.0),
        reason: '#4CAF50 is too light for any foreground to reach 3:1');
    expect(ratio, lessThan(4.5));
    expect(
      ratio,
      greaterThanOrEqualTo(ceiling - 0.001),
      reason: 'onPrimary must be the best light foreground the palette allows',
    );
  });

  test('every brand surface keeps its pinned contrast floor', () {
    for (final dark in [false, true]) {
      AppColor.isDark = dark;
      final surfaces = brandSurfaces();

      for (final entry in brandSurfaceFloors.entries) {
        final ratio = contrastRatio(AppColor.onPrimary, surfaces[entry.key]!);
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
      AppColor.isDark = dark;

      final pairings = <String, List<Color>>{
        'amber warning toast': <Color>[AppColor.onStatus, AppColor.warning],
        'red error toast': <Color>[AppColor.onStatus, AppColor.danger],
        'green success toast': <Color>[
          AppColor.onPrimarySurface,
          AppColor.primarySurface,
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
    AppColor.isDark = false;

    expect(
      contrastRatio(AppColor.black, AppColor.warning),
      greaterThanOrEqualTo(4.5),
      reason: 'the amber surface carries the dark ink token',
    );
    expect(
      contrastRatio(AppColor.onPrimary, AppColor.warning),
      lessThan(4.5),
      reason: 'white ink must not come back on the amber surface',
    );
    expect(AppColor.onStatus, AppColor.black,
        reason: 'the light theme status ink is the black token');
  });

  test('the status ink stays dark in the dark theme', () {
    AppColor.isDark = true;

    expect(
      relativeLuminance(AppColor.onStatus),
      lessThan(0.2),
      reason: 'the bright status surfaces need dark ink in either theme',
    );
    expect(
      contrastRatio(AppColor.onStatus, AppColor.warning),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('every text token clears WCAG body text on the card surface', () {
    for (final dark in [false, true]) {
      AppColor.isDark = dark;
      final tokens = <String, Color>{
        'primaryText': AppColor.primaryText,
        'dangerText': AppColor.dangerText,
        'successText': AppColor.successText,
        'warningText': AppColor.warningText,
        'dangerSoftText': AppColor.dangerSoftText,
      };

      for (final entry in tokens.entries) {
        final ratio = contrastRatio(entry.value, AppColor.white);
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
      AppColor.isDark = dark;

      expect(AppColor.primaryText, isNot(AppColor.primaryColor1));
      expect(AppColor.dangerText, isNot(AppColor.danger));
      expect(AppColor.successText, isNot(AppColor.success));
      expect(AppColor.warningText, isNot(AppColor.warning));
      expect(AppColor.dangerSoftText, isNot(AppColor.dangerSoft));
    }
  });

  test('the brand border token clears the 3:1 non-text floor on the card', () {
    for (final dark in [false, true]) {
      AppColor.isDark = dark;
      final ratio = contrastRatio(AppColor.primaryBorder, AppColor.white);
      expect(
        ratio,
        greaterThanOrEqualTo(3.0),
        reason: 'primaryBorder on the card surface is '
            '${ratio.toStringAsFixed(3)}:1 in the '
            '${dark ? 'dark' : 'light'} theme, floor 3.0',
      );
      expect(
        AppColor.primaryBorder,
        isNot(AppColor.primaryColor1),
        reason: 'the accent cannot carry a UI-component boundary',
      );
    }
  });

  test('the status text twins clear WCAG body text on the card surface', () {
    for (final dark in [false, true]) {
      AppColor.isDark = dark;
      final tokens = <String, Color>{
        'warningText': AppColor.warningText,
        'dangerSoftText': AppColor.dangerSoftText,
      };

      for (final entry in tokens.entries) {
        final ratio = contrastRatio(entry.value, AppColor.white);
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
    AppColor.isDark = false;

    expect(
      contrastRatio(AppColor.warning, AppColor.white),
      lessThan(4.5),
      reason: 'warning is the amber fill, not label ink',
    );
    expect(
      contrastRatio(AppColor.dangerSoft, AppColor.white),
      lessThan(4.5),
      reason: 'dangerSoft is the soft-red fill, not label ink',
    );
  });

  test('the surface twins stay too weak to carry a label', () {
    AppColor.isDark = false;

    // The residual this pass removed: the bright brand hues are fills, and
    // as ink they fall under the WCAG body-text floor on the light card.
    expect(
      contrastRatio(AppColor.primaryColor1, AppColor.white),
      lessThan(4.5),
      reason: 'primaryColor1 is the accent/fill, not label ink',
    );
    expect(
      contrastRatio(AppColor.danger, AppColor.white),
      lessThan(4.5),
      reason: 'danger is the error fill, not label ink',
    );
    expect(
      contrastRatio(AppColor.success, AppColor.white),
      lessThan(4.5),
      reason: 'success is the status fill, not label ink',
    );
  });
}
