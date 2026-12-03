import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/water_tracker/water_tracker_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import '../support/pump_app.dart';

void main() {
  setUp(registerAppDependencies);

  testWidgets('renders at 2.0 text scale without overflow', (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpApp(
      GetMaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(2.0),
            ),
            child: const WaterTrackerView(),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 10));

    expect(tester.takeException(), isNull);
  });
}
