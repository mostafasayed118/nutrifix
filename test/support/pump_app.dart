import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

/// Pumps [widget] inside a provider container.
///
/// Every widget test gets a fresh container, so providers never leak state
/// between cases the way the old global GetX container did. Pass [container]
/// when the test needs to seed or inspect providers before the first frame;
/// pass [overrides] for a one-off fake.
extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget widget, {
    ProviderContainer? container,
    List<Override> overrides = const <Override>[],
  }) {
    final resolved = container ?? ProviderContainer(overrides: overrides);
    if (container == null) {
      addTearDown(resolved.dispose);
    }
    return pumpWidget(
      UncontrolledProviderScope(container: resolved, child: widget),
    );
  }
}

/// A [MaterialApp] host mounted on [AppRoutes.rootNavigatorKey].
///
/// Production mounts the root navigator on that key (`lib/main.dart`) and the
/// feedback helpers resolve their context through it, so an unkeyed test host
/// makes `showAppSnackBar`/`showAppDialog` silently no-op. Use this helper
/// for hosts that exercise feedback paths.
Widget keyedApp({required Widget home, Locale locale = const Locale('en')}) {
  return MaterialApp(
    navigatorKey: AppRoutes.rootNavigatorKey,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: home,
  );
}
