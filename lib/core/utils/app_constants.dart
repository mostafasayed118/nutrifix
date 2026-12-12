/// Immutable technical identifiers shared by the app.
///
/// These are not display text and do not live in the ARB files: font family
/// names are theme inputs, and [onBoardingkey] is a storage key.
class AppConstants {
  AppConstants._();

  static const String fontFamilyPoppins = 'Poppins';

  /// Body text. DS00 uses Poppins for Latin; Arabic glyphs fall back to
  /// [fontFamilyCairo] through the theme fontFamilyFallback.
  static const String fontFamilyBody = 'Poppins';
  static const String fontFamilyCairo = 'Cairo';
  static const String fontFamilyKhand = 'Khand';
  static const String onBoardingkey = 'onBoarding';
}
