import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/widget/normal_button.dart';
import 'package:nutrifix/widget/secondary_button.dart';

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

void main() {
  testWidgets('a brand surface keeps a light on-brand foreground in dark mode',
      (tester) async {
    await tester.pumpApp(
      MaterialApp(
        theme: ThemeData(
          brightness: Brightness.dark,
          extensions: [AppColorTheme.dark],
        ),
        home: Scaffold(
          body: SecondaryButton(icon: Icons.add, onPress: () {}),
        ),
      ),
    );

    final container = tester.widget<Container>(
      find.descendant(
        of: find.byType(SecondaryButton),
        matching: find.byType(Container),
      ),
    );
    final decoration = container.decoration! as BoxDecoration;
    expect(decoration.color, AppColorTheme.dark.primarySurface,
        reason: 'the surface really is the brand green');
    expect(decoration.color, isNot(AppColorTheme.dark.primaryColor1),
        reason: 'the button surface is the contrast-safe variant');

    final icon = tester.widget<Icon>(find.byType(Icon));
    expect(icon.color, AppColorTheme.dark.onPrimary);
    expect(icon.color, isNot(AppColorTheme.dark.white),
        reason: 'the foreground must not become the dark surface colour');
    expect(relativeLuminance(icon.color!), greaterThan(0.5));
  });

  testWidgets('a primary button label stays light in dark mode',
      (tester) async {
    await tester.pumpApp(
      MaterialApp(
        theme: ThemeData(
          brightness: Brightness.dark,
          extensions: [AppColorTheme.dark],
        ),
        home: Scaffold(
          body: NormalButton(
            textColor: AppColorTheme.dark.onPrimary,
            text: 'Go',
            onPressed: () {},
            backgroundColor: AppColorTheme.dark.primarySurface,
            widthSize: 120,
            heightSize: 44,
            borderColor: AppColorTheme.dark.primarySurface,
            fontSize: 14,
          ),
        ),
      ),
    );

    final text = tester.widget<Text>(find.text('Go'));
    expect(text.style?.color, AppColorTheme.dark.onPrimary);
    expect(text.style?.color, isNot(AppColorTheme.dark.white));
    expect(relativeLuminance(text.style!.color!), greaterThan(0.5));
  });

  testWidgets('the light theme renders the same light foreground',
      (tester) async {
    await tester.pumpApp(
      MaterialApp(
        home: Scaffold(
          body: SecondaryButton(icon: Icons.add, onPress: () {}),
        ),
      ),
    );

    final icon = tester.widget<Icon>(find.byType(Icon));
    expect(icon.color, const Color(0xFFFFFFFF));
    expect(icon.color, isNot(AppColorTheme.light.backgroundColor));
  });
}
