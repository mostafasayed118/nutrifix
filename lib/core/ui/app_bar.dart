import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';

/// The app's standard top bar.
///
/// Every screen bar in the app shares the surface color and flat elevation;
/// those live here so a screen only declares what differs (title, leading,
/// actions). [centerTitle] defaults to true, the modal site value — the two
/// sites that omitted it pass false. Sites with a non-modal background pass
/// [backgroundColor] explicitly.
extension AppBarContext on BuildContext {
  PreferredSizeWidget appBar({
    Widget? title,
    Widget? leading,
    List<Widget>? actions,
    Color? backgroundColor,
    bool centerTitle = true,
  }) {
    return AppBar(
      backgroundColor: backgroundColor ?? appColors.backgroundColor,
      elevation: 0,
      centerTitle: centerTitle,
      leading: leading,
      title: title,
      actions: actions,
    );
  }

  /// The modal bar title style: black, bold, [fontSize] (20 unless the screen
  /// deviates), Poppins unless the screen uses another family.
  Widget appBarTitle(
    String text, {
    double fontSize = 20,
    String? fontFamily = AppConstants.fontFamilyPoppins,
  }) {
    return Text(
      text,
      style: TextStyle(
        color: appColors.black,
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        fontFamily: fontFamily,
      ),
    );
  }
}

/// The standard back affordance: a 40x40 radius-10 box (margin 8) holding
/// the left-arrow asset.
///
/// [screenWidth] switches to the proportional variant three BMI/notification
/// screens use (box at 10% of screen width, icon at 8%). [semanticLabel]
/// wraps the button in button semantics, excluding the inkwell from the
/// semantics tree unless [excludeSemantics] is false. [decorated] drops the
/// (transparent) decoration for the one site that never had it. The tap
/// action stays at the call site: pop vs maybePop vs custom callbacks differ
/// per screen and are passed verbatim via [onTap].
Widget appBarBackButton({
  required VoidCallback onTap,
  String? semanticLabel,
  EdgeInsetsGeometry margin = const EdgeInsets.all(8),
  double? screenWidth,
  Widget? icon,
  Key? key,
  bool decorated = true,
  bool excludeSemantics = true,
}) {
  final double boxSize =
      screenWidth == null ? 40 : math.max(32, screenWidth * 0.1);
  final double iconSize = screenWidth == null ? 30 : screenWidth * 0.08;
  final double radius = screenWidth == null ? 10 : screenWidth * 0.02;
  Widget child = InkWell(
    key: key,
    onTap: onTap,
    child: Container(
      margin: margin,
      height: boxSize,
      width: boxSize,
      alignment: Alignment.center,
      decoration: decorated
          ? BoxDecoration(borderRadius: BorderRadius.circular(radius))
          : null,
      child: icon ??
          Image.asset(
            AppAssets.leftArrowIcon,
            width: iconSize,
            height: iconSize,
            fit: BoxFit.contain,
          ),
    ),
  );
  if (semanticLabel != null) {
    child = Semantics(
      button: true,
      label: semanticLabel,
      child: excludeSemantics ? ExcludeSemantics(child: child) : child,
    );
  }
  return child;
}

/// The standard "more" action: the two-dots box that opens the select hub.
///
/// Same box anatomy as [appBarBackButton]; [screenWidth] selects the
/// proportional variant. The navigation itself stays at the call site
/// (`AppRoutes.navigate` and a raw `Navigator.push` both exist in the app).
Widget appBarMoreButton({
  required VoidCallback onTap,
  String? semanticLabel,
  EdgeInsetsGeometry margin = const EdgeInsets.all(8),
  double? screenWidth,
}) {
  final double boxSize =
      screenWidth == null ? 40 : math.max(32, screenWidth * 0.1);
  final double iconSize = screenWidth == null ? 30 : screenWidth * 0.08;
  final double radius = screenWidth == null ? 10 : screenWidth * 0.02;
  Widget child = InkWell(
    onTap: onTap,
    child: Container(
      margin: margin,
      height: boxSize,
      width: boxSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Image.asset(
        AppAssets.twoDotsIcon,
        width: iconSize,
        height: iconSize,
        fit: BoxFit.contain,
      ),
    ),
  );
  if (semanticLabel != null) {
    child = Semantics(
      button: true,
      label: semanticLabel,
      child: ExcludeSemantics(child: child),
    );
  }
  return child;
}
