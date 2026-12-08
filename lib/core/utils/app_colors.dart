import 'package:flutter/material.dart';

class AppColor {
  /// Runtime palette switch. Every getter below reads it, so flipping this
  /// flag re-themes the whole app on the next rebuild.
  static bool isDark = false;

  // Dark counterparts are inlined per getter: brand hues stay close to their
  // light values (only lifted where the dark surface needs the contrast);
  // surfaces and text are inverted.
  static Color get primaryColor1 =>
      isDark ? const Color(0xFF2FA3AB) : const Color(0xFF016A70);
  static Color get primaryColor2 =>
      isDark ? const Color(0xFF2FA3AB) : const Color(0xFF016A70);
  static Color get primaryColor3 =>
      isDark ? const Color(0xFF45B3B8) : const Color(0xFF349A9F);
  static Color get primaryColor4 =>
      isDark ? const Color(0xFF006692) : const Color(0xFF006692);
  static Color get primaryColor6 =>
      isDark ? const Color(0xFF48AB5F) : const Color(0xFF146D24);
  static Color get primaryColor7 =>
      isDark ? const Color(0xFF00FF0A) : const Color(0xFF00FF0A);
  static Color get primaryColor8 =>
      isDark ? const Color(0xFFC58BF2) : const Color(0xFFC58BF2);
  //
  static Color get secondaryColor1 =>
      isDark ? const Color(0xFF2A2A33) : const Color(0xFFFFFFFF);
  static Color get secondaryColor2 =>
      isDark ? const Color(0xFF3A3A44) : const Color(0xFFF9EAEB);
  static Color get secondaryColor3 =>
      isDark ? const Color(0xFFE89770) : const Color(0xFFE0855C);
  static Color get secondaryColor4 =>
      isDark ? const Color(0xFFA9D4FF) : const Color(0xFF9DCEFF);
  static Color get secondaryColor5 =>
      isDark ? const Color(0xFFA3B1FF) : const Color(0xFF92A3FD);

  static List<Color> get primaryG1 => isDark
      ? const [Color(0xff1A5F88), Color(0xff357A3C)]
      : [primaryColor4, primaryColor1];
  static List<Color> get primaryG4 => isDark
      ? const [Color(0xff1A5F88), Color(0xff5B7FA8)]
      : [primaryColor4, secondaryColor4];
  static List<Color> get primaryG5 => isDark
      ? const [Color(0xff357A3C), Color(0xff2F6B47), Color(0xff1C1C22)]
      : [primaryColor1, primaryColor6, white];
  static List<Color> get primaryG6 => isDark
      ? const [Color(0xff5B7FA8), Color(0xff1A5F88)]
      : [secondaryColor4, primaryColor4];
  static List<Color> get primaryG7 => [
        primaryColor1.withValues(alpha: 0.3),
        primaryColor1,
      ];
  static List<Color> get primaryG8 => isDark
      ? const [Color(0xff357A3C), Color(0xff1A5F88)]
      : [primaryColor1, primaryColor4];

  static Color get black =>
      isDark ? const Color(0xFFF2F2F4) : const Color(0xFF211A1B);
  static Color get gray =>
      isDark ? const Color(0xFFB4AEB6) : const Color(0xFF3E4949);
  static Color get lightGray =>
      isDark ? const Color(0xFF1E1E24) : const Color(0xFFFFF0F1);
  static Color get red =>
      isDark ? const Color(0xFFFFB4AB) : const Color(0xFFBA1A1A);
  static Color get white =>
      isDark ? const Color(0xFF1C1C22) : const Color(0xFFFFFFFF);
  static Color get backgroundColor =>
      isDark ? const Color(0xFF101014) : const Color(0xFFFFF8F7);

  /// Foreground for content drawn ON a primary/brand surface (button label,
  /// icon, text on a brand card or gradient). Stays light in both themes so
  /// white-on-green keeps the same look in dark mode as in light mode.
  /// Never use [white] for this: it inverts to a dark surface color.
  static Color get onPrimary =>
      isDark ? const Color(0xFFF4F7F4) : const Color(0xFFFFFFFF);

  /// Foreground for content drawn ON a secondary/tertiary brand surface.
  static Color get onSecondary =>
      isDark ? const Color(0xFFEFF2FF) : const Color(0xFFFFFFFF);

  /// Dark ink for content drawn ON a bright status surface (the amber and red
  /// toasts). The status hues keep the same bright value in either theme, so
  /// their ink has to stay dark in either theme: [black] inverts to a light
  /// ink in the dark theme and would drop to 1.55:1 on the amber surface.
  static Color get onStatus => isDark ? const Color(0xFF1D1617) : black;

  /// Ink for content drawn ON [primarySurface] as body text. The DS00 primary
  /// is a deep teal in both themes, so the light theme needs the same light
  /// ink as the dark one (9.3:1 light, 5.4:1 dark); the old dark-ink variant
  /// only worked on the previous medium-green surface.
  static Color get onPrimarySurface => onPrimary;

  /// Shadow tint for elevated surfaces. Replaces Colors.black12/black26 so
  /// shadows lift in dark mode instead of disappearing.
  static Color get shadow =>
      isDark ? const Color(0x59000000) : const Color(0x1A000000);

  /// Hairline separator tint.
  static Color get divider =>
      isDark ? const Color(0xFF2A2A31) : const Color(0xFFBEC8C9);

  /// Filled brand surface that carries a white foreground (primary CTAs,
  /// filled chips, brand badges). Deeper than [primaryColor1] so white text
  /// and icons clear WCAG 2.2: 3.9:1 in light mode (large-text AA) and
  /// 4.7:1 in dark mode (body-text AA). Keep [primaryColor1] for accents,
  /// gradients, icons on light surfaces and progress fills.
  static Color get primarySurface =>
      isDark ? const Color(0xFF016A70) : const Color(0xFF005055);

  /// Dim layer behind modals and image overlays.
  static Color get scrim =>
      isDark ? const Color(0x99000000) : const Color(0x66000000);

  /// Informational accent (cyan-blue).
  static Color get info =>
      isDark ? const Color(0xFF5CB8D0) : const Color(0xFF399DB8);

  /// Coral secondary accent.
  static Color get accent =>
      isDark ? const Color(0xFFFF8A7E) : const Color(0xFFF95C54);

  /// Teal accent (notification LED, secondary highlights).
  static Color get teal =>
      isDark ? const Color(0xFF59C1BD) : const Color(0xFF59C1BD);

  /// Destructive red.
  static Color get danger =>
      isDark ? const Color(0xFFFF6B5E) : const Color(0xFFF44336);

  /// Brand green as TEXT ink. [primaryColor1] is a bright accent and only
  /// reaches 2.66:1 on the light card surface, so it cannot carry a label.
  /// This ink keeps the same green family and clears WCAG 2.2 body text:
  /// 4.90:1 on the light card, 10.09:1 on the dark one.
  static Color get primaryText =>
      isDark ? const Color(0xFF84D3DA) : const Color(0xFF005055);

  /// Brand green as a UI-COMPONENT BOUNDARY stroke: input borders, focused
  /// borders, text cursors. [primaryColor1] is a bright accent and only
  /// reaches 2.66:1 on the light card surface, under the WCAG 2.2 1.4.11
  /// floor of 3:1 for a non-text boundary. Same values as [primaryText]
  /// (4.90:1 light / 10.09:1 dark on the card surface), kept as its own
  /// token so the role stays explicit at every call site.
  static Color get primaryBorder =>
      isDark ? const Color(0xFF84D3DA) : const Color(0xFF005055);

  /// Destructive red as TEXT ink. [danger] stays the fill for error
  /// surfaces; this variant clears body text on the light card (6.26:1)
  /// and on the dark one (9.99:1).
  static Color get dangerText =>
      isDark ? const Color(0xFFFFB4AB) : const Color(0xFFB3261E);

  /// Green status as TEXT ink. [success] is the fill for status surfaces
  /// (2.11:1 on the light card, far below the body-text floor); this
  /// variant clears it: 7.53:1 light, 10.87:1 dark.
  static Color get successText =>
      isDark ? const Color(0xFF9ADFA4) : const Color(0xFF1B5E20);

  /// Amber status as TEXT ink. [warning] stays the fill for the BMI ring
  /// and the warning toast (1.66:1 on the light card, far below the
  /// body-text floor); this variant keeps the same amber family and
  /// clears it: 5.62:1 light, 11.91:1 dark.
  static Color get warningText =>
      isDark ? const Color(0xFFFFD27A) : const Color(0xFF8A5B00);

  /// Soft red as TEXT ink. [dangerSoft] stays the fill for the BMI ring
  /// (2.96:1 on the light card); this variant keeps the same pink/red
  /// family and clears the body-text floor: 6.47:1 light, 9.98:1 dark.
  static Color get dangerSoftText =>
      isDark ? const Color(0xFFFFB1C6) : const Color(0xFFB01B4B);

  /// Amber status: BMI underweight and the warning toast.
  static Color get warning =>
      isDark ? const Color(0xFFFFB800) : const Color(0xFFFFB800);

  /// Green status: BMI normal.
  static Color get success =>
      isDark ? const Color(0xFF00CA39) : const Color(0xFF00CA39);

  /// Soft red status: BMI overweight.
  static Color get dangerSoft =>
      isDark ? const Color(0xFFFF5858) : const Color(0xFFFF5858);

  /// Deep teal backdrop of the launch splash.
  static Color get splash =>
      isDark ? const Color(0xFF0A5A6A) : const Color(0xFF0A5A6A);
}
