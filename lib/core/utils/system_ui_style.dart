import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// System bar styling for the app root.
///
/// Android 15/16 force edge-to-edge: the status and navigation bars are
/// transparent and the app draws behind them. The in-app theme is independent
/// of the OS dark mode (`themeMode` comes from `ThemeController`), so the bar
/// icons must follow the in-app brightness instead of the window theme —
/// otherwise light icons land on the near-white bottom bar, or dark icons on
/// the near-black one.
SystemUiOverlayStyle appSystemUiOverlayStyle(Brightness brightness) {
  final bool isLight = brightness == Brightness.light;
  final Brightness iconBrightness =
      isLight ? Brightness.dark : Brightness.light;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: iconBrightness,
    statusBarBrightness: isLight ? Brightness.light : Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarIconBrightness: iconBrightness,
    systemNavigationBarContrastEnforced: false,
  );
}
