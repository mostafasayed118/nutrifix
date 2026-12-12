import 'package:material_ui/material_ui.dart';

/// The app palette as a [ThemeExtension].
///
/// [light] and [dark] carry the exact values the old static getters returned
/// in each mode. Widgets read the active instance with `context.appColors`;
/// switching the theme is owned by the Riverpod ThemeController and the
/// MaterialApp theme, so this file holds no mutable global state.
class AppColorTheme extends ThemeExtension<AppColorTheme> {
  const AppColorTheme({
    required this.primaryColor1,
    required this.primaryColor2,
    required this.primaryColor3,
    required this.primaryColor4,
    required this.primaryColor6,
    required this.primaryColor7,
    required this.primaryColor8,
    required this.secondaryColor1,
    required this.secondaryColor2,
    required this.secondaryColor3,
    required this.secondaryColor4,
    required this.secondaryColor5,
    required this.primaryG1,
    required this.primaryG4,
    required this.primaryG5,
    required this.primaryG6,
    required this.primaryG7,
    required this.primaryG8,
    required this.black,
    required this.gray,
    required this.lightGray,
    required this.red,
    required this.white,
    required this.backgroundColor,
    required this.onPrimary,
    required this.onSecondary,
    required this.onStatus,
    required this.onPrimarySurface,
    required this.shadow,
    required this.divider,
    required this.primarySurface,
    required this.scrim,
    required this.info,
    required this.accent,
    required this.teal,
    required this.danger,
    required this.primaryText,
    required this.primaryBorder,
    required this.dangerText,
    required this.successText,
    required this.warningText,
    required this.dangerSoftText,
    required this.warning,
    required this.success,
    required this.dangerSoft,
    required this.splash,
  });

  final Color primaryColor1;
  final Color primaryColor2;
  final Color primaryColor3;
  final Color primaryColor4;
  final Color primaryColor6;
  final Color primaryColor7;
  final Color primaryColor8;
  final Color secondaryColor1;
  final Color secondaryColor2;
  final Color secondaryColor3;
  final Color secondaryColor4;
  final Color secondaryColor5;
  final List<Color> primaryG1;
  final List<Color> primaryG4;
  final List<Color> primaryG5;
  final List<Color> primaryG6;
  final List<Color> primaryG7;
  final List<Color> primaryG8;
  final Color black;
  final Color gray;
  final Color lightGray;
  final Color red;
  final Color white;
  final Color backgroundColor;

  /// Foreground for content drawn ON a primary/brand surface (button label,
  /// icon, text on a brand card or gradient). Stays light in both themes so
  /// white-on-green keeps the same look in dark mode as in light mode.
  /// Never use [white] for this: it inverts to a dark surface color.
  final Color onPrimary;
  final Color onSecondary;

  /// Dark ink for content drawn ON a bright status surface (the amber and red
  /// toasts). The status hues keep the same bright value in either theme, so
  /// their ink has to stay dark in either theme.
  final Color onStatus;

  /// Ink for content drawn ON [primarySurface] as body text.
  final Color onPrimarySurface;

  /// Shadow tint for elevated surfaces.
  final Color shadow;

  /// Hairline separator tint.
  final Color divider;

  /// Filled brand surface that carries a white foreground (primary CTAs,
  /// filled chips, brand badges). Deeper than [primaryColor1] so white text
  /// and icons clear WCAG 2.2.
  final Color primarySurface;

  /// Dim layer behind modals and image overlays.
  final Color scrim;
  final Color info;
  final Color accent;
  final Color teal;
  final Color danger;

  /// Brand green as TEXT ink. [primaryColor1] is a bright accent and does not
  /// clear body-text contrast on the card surface.
  final Color primaryText;

  /// Brand green as a UI-COMPONENT BOUNDARY stroke: input borders, focused
  /// borders, text cursors.
  final Color primaryBorder;

  /// Destructive red as TEXT ink.
  final Color dangerText;

  /// Green status as TEXT ink.
  final Color successText;

  /// Amber status as TEXT ink.
  final Color warningText;

  /// Soft red as TEXT ink.
  final Color dangerSoftText;

  /// Amber status: BMI underweight and the warning toast.
  final Color warning;

  /// Green status: BMI normal.
  final Color success;

  /// Soft red status: BMI overweight.
  final Color dangerSoft;

  /// Deep teal backdrop of the launch splash.
  final Color splash;

  static final AppColorTheme light = AppColorTheme(
    primaryColor1: const Color(0xFF016A70),
    primaryColor2: const Color(0xFF016A70),
    primaryColor3: const Color(0xFF349A9F),
    primaryColor4: const Color(0xFF006692),
    primaryColor6: const Color(0xFF146D24),
    primaryColor7: const Color(0xFF00FF0A),
    primaryColor8: const Color(0xFFC58BF2),
    secondaryColor1: const Color(0xFFFFFFFF),
    secondaryColor2: const Color(0xFFF9EAEB),
    secondaryColor3: const Color(0xFFE0855C),
    secondaryColor4: const Color(0xFF9DCEFF),
    secondaryColor5: const Color(0xFF92A3FD),
    primaryG1: const [Color(0xFF006692), Color(0xFF016A70)],
    primaryG4: const [Color(0xFF006692), Color(0xFF9DCEFF)],
    primaryG5: const [Color(0xFF016A70), Color(0xFF146D24), Color(0xFFFFFFFF)],
    primaryG6: const [Color(0xFF9DCEFF), Color(0xFF006692)],
    primaryG7: [
      const Color(0xFF016A70).withValues(alpha: 0.3),
      const Color(0xFF016A70),
    ],
    primaryG8: const [Color(0xFF016A70), Color(0xFF006692)],
    black: const Color(0xFF211A1B),
    gray: const Color(0xFF3E4949),
    lightGray: const Color(0xFFFFF0F1),
    red: const Color(0xFFBA1A1A),
    white: const Color(0xFFFFFFFF),
    backgroundColor: const Color(0xFFFFF8F7),
    onPrimary: const Color(0xFFFFFFFF),
    onSecondary: const Color(0xFFFFFFFF),
    onStatus: const Color(0xFF211A1B),
    onPrimarySurface: const Color(0xFFFFFFFF),
    shadow: const Color(0x1A000000),
    divider: const Color(0xFFBEC8C9),
    primarySurface: const Color(0xFF005055),
    scrim: const Color(0x66000000),
    info: const Color(0xFF399DB8),
    accent: const Color(0xFFF95C54),
    teal: const Color(0xFF59C1BD),
    danger: const Color(0xFFF44336),
    primaryText: const Color(0xFF005055),
    primaryBorder: const Color(0xFF005055),
    dangerText: const Color(0xFFB3261E),
    successText: const Color(0xFF1B5E20),
    warningText: const Color(0xFF8A5B00),
    dangerSoftText: const Color(0xFFB01B4B),
    warning: const Color(0xFFFFB800),
    success: const Color(0xFF00CA39),
    dangerSoft: const Color(0xFFFF5858),
    splash: const Color(0xFF0A5A6A),
  );

  static final AppColorTheme dark = AppColorTheme(
    primaryColor1: const Color(0xFF2FA3AB),
    primaryColor2: const Color(0xFF2FA3AB),
    primaryColor3: const Color(0xFF45B3B8),
    primaryColor4: const Color(0xFF006692),
    primaryColor6: const Color(0xFF48AB5F),
    primaryColor7: const Color(0xFF00FF0A),
    primaryColor8: const Color(0xFFC58BF2),
    secondaryColor1: const Color(0xFF2A2A33),
    secondaryColor2: const Color(0xFF3A3A44),
    secondaryColor3: const Color(0xFFE89770),
    secondaryColor4: const Color(0xFFA9D4FF),
    secondaryColor5: const Color(0xFFA3B1FF),
    primaryG1: const [Color(0xFF1A5F88), Color(0xFF357A3C)],
    primaryG4: const [Color(0xFF1A5F88), Color(0xFF5B7FA8)],
    primaryG5: const [Color(0xFF357A3C), Color(0xFF2F6B47), Color(0xFF1C1C22)],
    primaryG6: const [Color(0xFF5B7FA8), Color(0xFF1A5F88)],
    primaryG7: [
      const Color(0xFF2FA3AB).withValues(alpha: 0.3),
      const Color(0xFF2FA3AB),
    ],
    primaryG8: const [Color(0xFF357A3C), Color(0xFF1A5F88)],
    black: const Color(0xFFF2F2F4),
    gray: const Color(0xFFB4AEB6),
    lightGray: const Color(0xFF1E1E24),
    red: const Color(0xFFFFB4AB),
    white: const Color(0xFF1C1C22),
    backgroundColor: const Color(0xFF101014),
    onPrimary: const Color(0xFFF4F7F4),
    onSecondary: const Color(0xFFEFF2FF),
    onStatus: const Color(0xFF1D1617),
    onPrimarySurface: const Color(0xFFF4F7F4),
    shadow: const Color(0x59000000),
    divider: const Color(0xFF2A2A31),
    primarySurface: const Color(0xFF016A70),
    scrim: const Color(0x99000000),
    info: const Color(0xFF5CB8D0),
    accent: const Color(0xFFFF8A7E),
    teal: const Color(0xFF59C1BD),
    danger: const Color(0xFFFF6B5E),
    primaryText: const Color(0xFF84D3DA),
    primaryBorder: const Color(0xFF84D3DA),
    dangerText: const Color(0xFFFFB4AB),
    successText: const Color(0xFF9ADFA4),
    warningText: const Color(0xFFFFD27A),
    dangerSoftText: const Color(0xFFFFB1C6),
    warning: const Color(0xFFFFB800),
    success: const Color(0xFF00CA39),
    dangerSoft: const Color(0xFFFF5858),
    splash: const Color(0xFF0A5A6A),
  );

  @override
  AppColorTheme copyWith({
    Color? primaryColor1,
    Color? primaryColor2,
    Color? primaryColor3,
    Color? primaryColor4,
    Color? primaryColor6,
    Color? primaryColor7,
    Color? primaryColor8,
    Color? secondaryColor1,
    Color? secondaryColor2,
    Color? secondaryColor3,
    Color? secondaryColor4,
    Color? secondaryColor5,
    List<Color>? primaryG1,
    List<Color>? primaryG4,
    List<Color>? primaryG5,
    List<Color>? primaryG6,
    List<Color>? primaryG7,
    List<Color>? primaryG8,
    Color? black,
    Color? gray,
    Color? lightGray,
    Color? red,
    Color? white,
    Color? backgroundColor,
    Color? onPrimary,
    Color? onSecondary,
    Color? onStatus,
    Color? onPrimarySurface,
    Color? shadow,
    Color? divider,
    Color? primarySurface,
    Color? scrim,
    Color? info,
    Color? accent,
    Color? teal,
    Color? danger,
    Color? primaryText,
    Color? primaryBorder,
    Color? dangerText,
    Color? successText,
    Color? warningText,
    Color? dangerSoftText,
    Color? warning,
    Color? success,
    Color? dangerSoft,
    Color? splash,
  }) {
    return AppColorTheme(
      primaryColor1: primaryColor1 ?? this.primaryColor1,
      primaryColor2: primaryColor2 ?? this.primaryColor2,
      primaryColor3: primaryColor3 ?? this.primaryColor3,
      primaryColor4: primaryColor4 ?? this.primaryColor4,
      primaryColor6: primaryColor6 ?? this.primaryColor6,
      primaryColor7: primaryColor7 ?? this.primaryColor7,
      primaryColor8: primaryColor8 ?? this.primaryColor8,
      secondaryColor1: secondaryColor1 ?? this.secondaryColor1,
      secondaryColor2: secondaryColor2 ?? this.secondaryColor2,
      secondaryColor3: secondaryColor3 ?? this.secondaryColor3,
      secondaryColor4: secondaryColor4 ?? this.secondaryColor4,
      secondaryColor5: secondaryColor5 ?? this.secondaryColor5,
      primaryG1: primaryG1 ?? this.primaryG1,
      primaryG4: primaryG4 ?? this.primaryG4,
      primaryG5: primaryG5 ?? this.primaryG5,
      primaryG6: primaryG6 ?? this.primaryG6,
      primaryG7: primaryG7 ?? this.primaryG7,
      primaryG8: primaryG8 ?? this.primaryG8,
      black: black ?? this.black,
      gray: gray ?? this.gray,
      lightGray: lightGray ?? this.lightGray,
      red: red ?? this.red,
      white: white ?? this.white,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      onPrimary: onPrimary ?? this.onPrimary,
      onSecondary: onSecondary ?? this.onSecondary,
      onStatus: onStatus ?? this.onStatus,
      onPrimarySurface: onPrimarySurface ?? this.onPrimarySurface,
      shadow: shadow ?? this.shadow,
      divider: divider ?? this.divider,
      primarySurface: primarySurface ?? this.primarySurface,
      scrim: scrim ?? this.scrim,
      info: info ?? this.info,
      accent: accent ?? this.accent,
      teal: teal ?? this.teal,
      danger: danger ?? this.danger,
      primaryText: primaryText ?? this.primaryText,
      primaryBorder: primaryBorder ?? this.primaryBorder,
      dangerText: dangerText ?? this.dangerText,
      successText: successText ?? this.successText,
      warningText: warningText ?? this.warningText,
      dangerSoftText: dangerSoftText ?? this.dangerSoftText,
      warning: warning ?? this.warning,
      success: success ?? this.success,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      splash: splash ?? this.splash,
    );
  }

  @override
  AppColorTheme lerp(AppColorTheme? other, double t) {
    if (other == null) return this;
    if (identical(this, other)) return this;
    if (t == 0) return this;
    if (t == 1) return other;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColorTheme(
      primaryColor1: mix(primaryColor1, other.primaryColor1),
      primaryColor2: mix(primaryColor2, other.primaryColor2),
      primaryColor3: mix(primaryColor3, other.primaryColor3),
      primaryColor4: mix(primaryColor4, other.primaryColor4),
      primaryColor6: mix(primaryColor6, other.primaryColor6),
      primaryColor7: mix(primaryColor7, other.primaryColor7),
      primaryColor8: mix(primaryColor8, other.primaryColor8),
      secondaryColor1: mix(secondaryColor1, other.secondaryColor1),
      secondaryColor2: mix(secondaryColor2, other.secondaryColor2),
      secondaryColor3: mix(secondaryColor3, other.secondaryColor3),
      secondaryColor4: mix(secondaryColor4, other.secondaryColor4),
      secondaryColor5: mix(secondaryColor5, other.secondaryColor5),
      primaryG1: _lerpColors(primaryG1, other.primaryG1, t),
      primaryG4: _lerpColors(primaryG4, other.primaryG4, t),
      primaryG5: _lerpColors(primaryG5, other.primaryG5, t),
      primaryG6: _lerpColors(primaryG6, other.primaryG6, t),
      primaryG7: _lerpColors(primaryG7, other.primaryG7, t),
      primaryG8: _lerpColors(primaryG8, other.primaryG8, t),
      black: mix(black, other.black),
      gray: mix(gray, other.gray),
      lightGray: mix(lightGray, other.lightGray),
      red: mix(red, other.red),
      white: mix(white, other.white),
      backgroundColor: mix(backgroundColor, other.backgroundColor),
      onPrimary: mix(onPrimary, other.onPrimary),
      onSecondary: mix(onSecondary, other.onSecondary),
      onStatus: mix(onStatus, other.onStatus),
      onPrimarySurface: mix(onPrimarySurface, other.onPrimarySurface),
      shadow: mix(shadow, other.shadow),
      divider: mix(divider, other.divider),
      primarySurface: mix(primarySurface, other.primarySurface),
      scrim: mix(scrim, other.scrim),
      info: mix(info, other.info),
      accent: mix(accent, other.accent),
      teal: mix(teal, other.teal),
      danger: mix(danger, other.danger),
      primaryText: mix(primaryText, other.primaryText),
      primaryBorder: mix(primaryBorder, other.primaryBorder),
      dangerText: mix(dangerText, other.dangerText),
      successText: mix(successText, other.successText),
      warningText: mix(warningText, other.warningText),
      dangerSoftText: mix(dangerSoftText, other.dangerSoftText),
      warning: mix(warning, other.warning),
      success: mix(success, other.success),
      dangerSoft: mix(dangerSoft, other.dangerSoft),
      splash: mix(splash, other.splash),
    );
  }

  static List<Color> _lerpColors(List<Color> a, List<Color> b, double t) {
    if (t == 0) return a;
    if (t == 1) return b;
    final length = a.length > b.length ? a.length : b.length;
    return List<Color>.generate(length, (i) {
      final ca = i < a.length ? a[i] : b.last;
      final cb = i < b.length ? b[i] : a.last;
      return Color.lerp(ca, cb, t)!;
    });
  }
}

/// Reads the active [AppColorTheme] from the widget tree.
///
/// Falls back to [AppColorTheme.light] when no extension is registered, which
/// matches the old default palette in bare widget-test hosts.
extension AppColorThemeContext on BuildContext {
  AppColorTheme get appColors =>
      Theme.of(this).extension<AppColorTheme>() ?? AppColorTheme.light;
}
