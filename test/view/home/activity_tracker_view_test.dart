import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';
import 'package:nutrifix/view/home/activity_tracker_view.dart';

import '../../support/pump_app.dart';
import '../../support/temp_storage.dart';

void main() {
  setUpAll(() async {
    await initIsolatedAppStorage('activity_tracker_view');
  });

  testWidgets('renders the activity chart and latest activity rows', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: ActivityTrackerView(),
      ),
    );
    await tester.pump();
    // The view loads the persisted workout schedule on startup.
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.text(AppLocalizationsEn().activityTracker), findsOneWidget);
    expect(find.text(AppLocalizationsEn().todayTarget), findsOneWidget);
    expect(find.text(AppLocalizationsEn().activityProgress), findsOneWidget);
    expect(find.text(AppLocalizationsEn().latestWorkout), findsOneWidget);
  });

  testWidgets('the activity tracker back control pops to the host route', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpApp(
      MaterialApp(
        navigatorKey: navigatorKey,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: const Scaffold(body: Center(child: Text('HOST'))),
      ),
    );
    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
          builder: (context) => const ActivityTrackerView()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(
      find
          .descendant(
            of: find.byType(AppBar),
            matching: find.byType(InkWell),
          )
          .first,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(find.text('HOST'), findsOneWidget);
    expect(find.byType(ActivityTrackerView), findsNothing);
  });
}
