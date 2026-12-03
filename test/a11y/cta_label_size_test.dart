import 'dart:math' as math;

import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/water_tracker/water_tracker_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import '../support/pump_app.dart';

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

/// WCAG 2.2 large-text threshold: 18.66px bold (24px for regular text).
const double largeTextBold = 18.66;

/// WCAG 2.2 floor for large text.
const double largeTextFloor = 3.0;

void main() {
  setUp(registerAppDependencies);
  tearDown(() => AppColor.isDark = false);

  testWidgets('the water tracker CTA label is WCAG large text', (tester) async {
    await tester.pumpApp(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: WaterTrackerView(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 10));

    final l10n =
        AppLocalizations.of(tester.element(find.byType(WaterTrackerView)));
    final cta = find.widgetWithText(ElevatedButton, l10n.waterAddGlass);
    expect(cta, findsOneWidget);

    final label =
        find.descendant(of: cta, matching: find.text(l10n.waterAddGlass));
    expect(label, findsOneWidget);

    final text = tester.widget<Text>(label);
    final style = text.style!;

    expect(style.fontSize, greaterThanOrEqualTo(19));
    expect(style.fontWeight, FontWeight.w700);
    expect(
      style.fontSize! >= largeTextBold && style.fontWeight == FontWeight.w700,
      isTrue,
      reason: 'the CTA label must qualify for the WCAG large-text threshold',
    );

    final ambient = DefaultTextStyle.of(tester.element(label));
    expect(
      ambient.style.merge(style).color,
      AppColor.onPrimary,
      reason: 'the label ink comes from the button foreground',
    );
  });

  test('the CTA surface clears the WCAG large-text floor', () {
    for (final dark in [false, true]) {
      AppColor.isDark = dark;
      final ratio = contrastRatio(AppColor.onPrimary, AppColor.primarySurface);

      expect(
        ratio,
        greaterThanOrEqualTo(largeTextFloor),
        reason:
            'primarySurface under onPrimary is ${ratio.toStringAsFixed(3)}:1 '
            'in the ${dark ? 'dark' : 'light'} theme, floor $largeTextFloor',
      );
    }
  });

  test('the CTA surface clears the body-text floor in both themes', () {
    for (final dark in [false, true]) {
      AppColor.isDark = dark;
      final ratio = contrastRatio(AppColor.onPrimary, AppColor.primarySurface);

      expect(
        ratio,
        greaterThanOrEqualTo(4.5),
        reason:
            'primarySurface under onPrimary is ${ratio.toStringAsFixed(3)}:1 '
            'in the ${dark ? 'dark' : 'light'} theme, floor 4.5',
      );
    }
  });
}
