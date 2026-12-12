import 'package:material_ui/material_ui.dart';

import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/utils/app_colors.dart';

/// The context under the root navigator's overlay.
///
/// Controllers and standalone helpers have no `BuildContext` of their own, so
/// feedback is shown on the root navigator. The overlay's context sits below
/// the navigator, which is what `showDialog` and `ScaffoldMessenger` require.
BuildContext? _rootOverlayContext() =>
    AppRoutes.rootNavigatorKey.currentState?.overlay?.context;

/// Shows a floating confirmation/error bar on the root navigator.
///
/// Silently does nothing when no app is mounted (unit tests, early startup).
void showAppSnackBar(
  String title,
  String message, {
  bool success = true,
  Duration? duration,
  double margin = 10,
}) {
  final colors = _rootOverlayContext()?.appColors ?? AppColorTheme.light;
  _showAppBar(
    success: success,
    duration: duration,
    margin: margin,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: colors.onPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          message,
          style: TextStyle(color: colors.onPrimary),
        ),
      ],
    ),
  );
}

/// Shows a one-line confirmation/error bar on the root navigator.
///
/// The message-only counterpart of [showAppSnackBar] for call sites that have
/// a single line of text. Same colors, icon and placement.
void showAppMessage(
  String message, {
  bool success = true,
  Duration? duration,
  double margin = 10,
}) {
  final colors = _rootOverlayContext()?.appColors ?? AppColorTheme.light;
  _showAppBar(
    success: success,
    duration: duration,
    margin: margin,
    child: Text(
      message,
      style: TextStyle(color: colors.onPrimary),
    ),
  );
}

void _showAppBar({
  required Widget child,
  required bool success,
  Duration? duration,
  double margin = 10,
}) {
  final context = _rootOverlayContext();
  if (context == null) {
    return;
  }
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) {
    return;
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(margin),
        backgroundColor:
            success ? context.appColors.primarySurface : context.appColors.red,
        duration: duration ?? Duration(seconds: success ? 2 : 3),
        dismissDirection: DismissDirection.horizontal,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        content: Row(
          children: [
            Icon(
              success ? Icons.check : Icons.error,
              color: context.appColors.onPrimary,
            ),
            const SizedBox(width: 8),
            Expanded(child: child),
          ],
        ),
      ),
    );
}

/// Shows [dialog] on the root navigator.
///
/// Does nothing when no app is mounted. Completes when the dialog closes,
/// whichever way it was dismissed, so callers cannot mistake a barrier tap for
/// a confirmation.
Future<void> showAppDialog(Widget dialog) async {
  final context = _rootOverlayContext();
  if (context == null) {
    return;
  }
  await showDialog<void>(
    context: context,
    builder: (_) => dialog,
  );
}
