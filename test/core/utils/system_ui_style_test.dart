import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/system_ui_style.dart';

void main() {
  group('appSystemUiOverlayStyle', () {
    test('light theme keeps dark icons on transparent bars', () {
      final style = appSystemUiOverlayStyle(Brightness.light);

      expect(style.statusBarIconBrightness, Brightness.dark);
      expect(style.systemNavigationBarIconBrightness, Brightness.dark);
      expect(style.statusBarBrightness, Brightness.light);
      expect(style.statusBarColor, Colors.transparent);
      expect(style.systemNavigationBarColor, Colors.transparent);
      expect(style.systemNavigationBarDividerColor, Colors.transparent);
      expect(style.systemNavigationBarContrastEnforced, isFalse);
    });

    test('dark theme keeps light icons on transparent bars', () {
      final style = appSystemUiOverlayStyle(Brightness.dark);

      expect(style.statusBarIconBrightness, Brightness.light);
      expect(style.systemNavigationBarIconBrightness, Brightness.light);
      expect(style.statusBarBrightness, Brightness.dark);
      expect(style.statusBarColor, Colors.transparent);
      expect(style.systemNavigationBarColor, Colors.transparent);
      expect(style.systemNavigationBarDividerColor, Colors.transparent);
      expect(style.systemNavigationBarContrastEnforced, isFalse);
    });

    test('iOS statusBarBrightness is the inverse of the icon brightness', () {
      for (final brightness in Brightness.values) {
        final style = appSystemUiOverlayStyle(brightness);
        expect(
          style.statusBarBrightness,
          brightness == Brightness.light ? Brightness.light : Brightness.dark,
        );
        expect(
          style.statusBarIconBrightness,
          brightness == Brightness.light ? Brightness.dark : Brightness.light,
        );
      }
    });

    test('the Android overlay flags are never set', () {
      for (final brightness in Brightness.values) {
        final style = appSystemUiOverlayStyle(brightness);
        expect(style.statusBarColor, Colors.transparent);
        expect(style.systemNavigationBarColor, Colors.transparent);
        expect(style.systemNavigationBarContrastEnforced, isFalse);
      }
    });
  });
}
