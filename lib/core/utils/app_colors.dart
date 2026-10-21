import 'package:flutter/material.dart';

class AppColor {
  /// Runtime palette switch. Every getter below reads it, so flipping this
  /// flag re-themes the whole app on the next rebuild.
  static bool isDark = false;

  /// Dark counterpart of every palette member. Brand hues stay close to their
  /// light values (only lifted where the dark surface needs the contrast);
  /// surfaces and text are inverted.
  static const Map<String, Color> _dark = <String, Color>{
    'primaryColor1': Color(0xff4CAF50),
    'primaryColor2': Color(0xff2FA3AB),
    'primaryColor3': Color(0xff45B3B8),
    'primaryColor4': Color(0xff3FA9DC),
    'primaryColor6': Color(0xff48AB5F),
    'primaryColor7': Color(0xff00FF0A),
    'primaryColor8': Color(0xffC58BF2),
    'primaryColor9': Color(0xff18FF04),
    'secondaryColor1': Color(0xff2A2A33),
    'secondaryColor2': Color(0xff3A3A44),
    'secondaryColor3': Color(0xffE89770),
    'secondaryColor4': Color(0xffA9D4FF),
    'secondaryColor5': Color(0xffA3B1FF),
    'black': Color(0xfff2f2f4),
    'gray': Color(0xffB4AEB6),
    'lightGray': Color(0xff1E1E24),
    'red': Color(0xffff0000),
    'white': Color(0xff1C1C22),
    'green': Color(0xff359a9f),
    'backgroundColor': Color(0xff101014),
  };

  static Color get primaryColor1 =>
      isDark ? _dark['primaryColor1']! : const Color(0xff4CAF50);
  static Color get primaryColor2 =>
      isDark ? _dark['primaryColor2']! : const Color(0xff016A70);
  static Color get primaryColor3 =>
      isDark ? _dark['primaryColor3']! : const Color(0xff349A9F);
  static Color get primaryColor4 =>
      isDark ? _dark['primaryColor4']! : const Color(0xff007CB1);
  static Color get primaryColor6 =>
      isDark ? _dark['primaryColor6']! : const Color(0xff48AB5F);
  static Color get primaryColor7 =>
      isDark ? _dark['primaryColor7']! : const Color(0xff00FF0A);
  static Color get primaryColor8 =>
      isDark ? _dark['primaryColor8']! : const Color(0xffC58BF2);
  static Color get primaryColor9 =>
      isDark ? _dark['primaryColor9']! : const Color(0xff18FF04);
  //
  static Color get secondaryColor1 =>
      isDark ? _dark['secondaryColor1']! : const Color(0xffFAFAFB);
  static Color get secondaryColor2 =>
      isDark ? _dark['secondaryColor2']! : const Color(0xffE2E1E1);
  static Color get secondaryColor3 =>
      isDark ? _dark['secondaryColor3']! : const Color(0xffE0855C);
  static Color get secondaryColor4 =>
      isDark ? _dark['secondaryColor4']! : const Color(0xff9DCEFF);
  static Color get secondaryColor5 =>
      isDark ? _dark['secondaryColor5']! : const Color(0xff92A3FD);

  static List<Color> get primaryG1 => isDark
      ? const [Color(0xff1A5F88), Color(0xff357A3C)]
      : [primaryColor4, primaryColor1];
  static List<Color> get primaryG2 => isDark
      ? const [Color(0xff236469), Color(0xff357A3C)]
      : [primaryColor3, primaryColor1];
  static List<Color> get primaryG3 => isDark
      ? const [Color(0xff2F6B47), Color(0xff236469)]
      : [primaryColor6, primaryColor3];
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
  static List<Color> get primaryG9 => isDark
      ? const [Color(0xff1C1C22), Color(0xff101014)]
      : [white, backgroundColor];
  // static List<Color> get secondaryG => [secondaryColor2, secondaryColor1];
  static List<Color> get secondaryG1 => isDark
      ? const [Color(0xff7E9BC4), Color(0xff7986C4)]
      : [secondaryColor4, secondaryColor5];

  static Color get black => isDark ? _dark['black']! : const Color(0xff1D1617);
  static Color get gray => isDark ? _dark['gray']! : const Color(0xff7B6F72);
  static Color get lightGray =>
      isDark ? _dark['lightGray']! : const Color(0xffF7F8F8);
  static Color get red => isDark ? _dark['red']! : const Color(0xffFF0000);
  static Color get white => isDark ? _dark['white']! : const Color(0xffFAFAF8);
  static Color get green => isDark ? _dark['green']! : const Color(0xff359a9f);
  static Color get backgroundColor =>
      isDark ? _dark['backgroundColor']! : const Color(0xffF5F5F5);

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

  /// Ink for content drawn ON [primarySurface] as body text. The light theme
  /// needs the dark ink (4.52:1); the dark theme needs the light ink
  /// (4.74:1), because [onPrimary] stays light while the surface gets
  /// deeper. [onPrimary] alone only clears the large-text floor (3.94:1).
  static Color get onPrimarySurface => isDark ? onPrimary : onStatus;

  /// Shadow tint for elevated surfaces. Replaces Colors.black12/black26 so
  /// shadows lift in dark mode instead of disappearing.
  static Color get shadow =>
      isDark ? const Color(0x59000000) : const Color(0x1A000000);

  /// Hairline separator tint.
  static Color get divider =>
      isDark ? const Color(0xFF2A2A31) : const Color(0xFFE2E1E1);

  /// Filled brand surface that carries a white foreground (primary CTAs,
  /// filled chips, brand badges). Deeper than [primaryColor1] so white text
  /// and icons clear WCAG 2.2: 3.9:1 in light mode (large-text AA) and
  /// 4.7:1 in dark mode (body-text AA). Keep [primaryColor1] for accents,
  /// gradients, icons on light surfaces and progress fills.
  static Color get primarySurface =>
      isDark ? const Color(0xFF2F7D34) : const Color(0xFF3E9143);

  /// Dim layer behind modals and image overlays.
  static Color get scrim =>
      isDark ? const Color(0x99000000) : const Color(0x66000000);

  /// Informational accent (cyan-blue).
  static Color get info =>
      isDark ? const Color(0xFF5CB8D0) : const Color(0xFF399DB8);

  /// Muted page and card surface.
  static Color get surfaceMuted =>
      isDark ? const Color(0xFF17171C) : const Color(0xFFF3F4F8);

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
      isDark ? const Color(0xFF8BD99B) : const Color(0xFF2F7D34);

  /// Brand green as a UI-COMPONENT BOUNDARY stroke: input borders, focused
  /// borders, text cursors. [primaryColor1] is a bright accent and only
  /// reaches 2.66:1 on the light card surface, under the WCAG 2.2 1.4.11
  /// floor of 3:1 for a non-text boundary. Same values as [primaryText]
  /// (4.90:1 light / 10.09:1 dark on the card surface), kept as its own
  /// token so the role stays explicit at every call site.
  static Color get primaryBorder =>
      isDark ? const Color(0xFF8BD99B) : const Color(0xFF2F7D34);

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

  /// Secondary label text.
  static Color get textSecondary =>
      isDark ? const Color(0xFFB9B2C4) : const Color(0xFFC5BDCD);

  /// Amber status: BMI underweight and the warning toast.
  static Color get warning =>
      isDark ? const Color(0xFFFFB800) : const Color(0xFFFFB800);

  /// Green status: BMI normal.
  static Color get success =>
      isDark ? const Color(0xFF00CA39) : const Color(0xFF00CA39);

  /// Soft red status: BMI overweight.
  static Color get dangerSoft =>
      isDark ? const Color(0xFFFF5858) : const Color(0xFFFF5858);

  /// Purple accent (photo progress track).
  static Color get purple =>
      isDark ? const Color(0xFFC77BD6) : const Color(0xFF9C27B0);

  /// Deep teal backdrop of the launch splash.
  static Color get splash =>
      isDark ? const Color(0xFF0A5A6A) : const Color(0xFF0A5A6A);
}
