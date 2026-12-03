import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/core/controller/medicine_controller.dart';
import 'package:nutrifix/core/settings/manual_health_store.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_ar.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';
import 'package:nutrifix/view/home/home_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/temp_storage.dart';
import '../../support/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final l10n = AppLocalizationsEn();

  setUpAll(() async {
    await initIsolatedGetStorage('manual_health');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await GetStorage().erase();
    Get.reset();
    registerAppDependencies();
    Get.put(MedicineController());
  });

  Future<void> pumpHome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: HomeView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> openStepsDialog(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('manualStepsCard')));
    await tester.pumpAndSettle();
  }

  Future<void> openHeartRateDialog(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('manualHeartRateCard')));
    await tester.pumpAndSettle();
  }

  testWidgets('1 steps dialog opens and pre-fills today steps', (
    tester,
  ) async {
    await ManualHealthStore().saveSteps(4321, DateTime.now());
    await pumpHome(tester);
    await openStepsDialog(tester);

    expect(find.text(l10n.manualHealthEnterSteps), findsOneWidget);
    expect(
      tester
          .widget<EditableText>(
            find.descendant(
              of: find.byKey(const Key('manualHealthValueField')),
              matching: find.byType(EditableText),
            ),
          )
          .controller
          .text,
      '4321',
    );
  });

  testWidgets('2 heart rate dialog opens and pre-fills today value', (
    tester,
  ) async {
    await ManualHealthStore().saveHeartRate(72, DateTime.now());
    await pumpHome(tester);
    await openHeartRateDialog(tester);

    expect(find.text(l10n.manualHealthEnterHeartRate), findsOneWidget);
    expect(
      tester
          .widget<EditableText>(
            find.descendant(
              of: find.byKey(const Key('manualHealthValueField')),
              matching: find.byType(EditableText),
            ),
          )
          .controller
          .text,
      '72',
    );
  });

  testWidgets('3 invalid steps shows localized error and saves nothing', (
    tester,
  ) async {
    await pumpHome(tester);
    await openStepsDialog(tester);
    await tester.enterText(
        find.byKey(const Key('manualHealthValueField')), '-1');
    await tester.tap(find.byKey(const Key('manualHealthSave')));
    await tester.pump();

    expect(find.text(l10n.manualHealthInvalidSteps), findsOneWidget);
    expect(ManualHealthStore().stepsFor(DateTime.now()), isNull);
  });

  testWidgets('4 invalid heart rate shows localized error and saves nothing', (
    tester,
  ) async {
    await pumpHome(tester);
    await openHeartRateDialog(tester);
    await tester.enterText(
      find.byKey(const Key('manualHealthValueField')),
      '300',
    );
    await tester.tap(find.byKey(const Key('manualHealthSave')));
    await tester.pump();

    expect(find.text(l10n.manualHealthInvalidHeartRate), findsOneWidget);
    expect(ManualHealthStore().heartRateFor(DateTime.now()), isNull);
  });

  testWidgets('5 future date shows localized error and saves nothing', (
    tester,
  ) async {
    await pumpHome(tester);
    await openStepsDialog(tester);
    await tester.enterText(
        find.byKey(const Key('manualHealthValueField')), '10');
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    await tester.enterText(
      find.byKey(const Key('manualHealthDateField')),
      ManualHealthStore.dateKey(tomorrow),
    );
    await tester.tap(find.byKey(const Key('manualHealthSave')));
    await tester.pump();

    expect(find.text(l10n.manualHealthFutureDate), findsOneWidget);
    expect(ManualHealthStore().stepsFor(tomorrow), isNull);
  });

  testWidgets('6 storage round trip for steps and heart rate', (tester) async {
    final store = ManualHealthStore();
    final date = DateTime(2026, 11, 20);
    await store.saveSteps(6400, date);
    await store.saveHeartRate(68, date);

    expect(store.stepsFor(date), 6400);
    expect(store.heartRateFor(date), 68);
    expect(store.entryFor(date)?['source'], ManualHealthStore.sourceManual);
    expect(store.entryFor(date)?['updatedAt'], isNotNull);
  });

  testWidgets('7 latest value replaces previous for same measurement', (
    tester,
  ) async {
    final store = ManualHealthStore();
    final date = DateTime(2026, 11, 21);
    await store.saveSteps(100, date);
    await store.saveSteps(200, date);

    expect(store.stepsFor(date), 200);
  });

  testWidgets('8 same-date write preserves the other measurement', (
    tester,
  ) async {
    final store = ManualHealthStore();
    final date = DateTime(2026, 11, 22);
    await store.saveHeartRate(70, date);
    await store.saveSteps(8000, date);

    expect(store.stepsFor(date), 8000);
    expect(store.heartRateFor(date), 70);

    await store.saveHeartRate(75, date);
    expect(store.stepsFor(date), 8000);
    expect(store.heartRateFor(date), 75);
  });

  testWidgets('9 validation strings are localized in en and ar', (
    tester,
  ) async {
    final en = AppLocalizationsEn();
    final ar = AppLocalizationsAr();
    expect(en.manualHealthInvalidSteps, isNotEmpty);
    expect(ar.manualHealthInvalidSteps, isNotEmpty);
    expect(en.manualHealthInvalidSteps, isNot(ar.manualHealthInvalidSteps));
    expect(en.manualHealthInvalidHeartRate, contains('30'));
    expect(ar.manualHealthInvalidHeartRate, contains('30'));
    expect(en.manualHealthFutureDate, isNotEmpty);
    expect(ar.manualHealthFutureDate, isNotEmpty);
  });

  testWidgets('10 dashboard reads manual values and shows -- when empty', (
    tester,
  ) async {
    final store = ManualHealthStore();
    final now = DateTime.now();
    await store.saveSteps(9000, now);
    await store.saveHeartRate(80, now);
    await pumpHome(tester);

    expect(find.text('9000'), findsOneWidget);
    expect(find.text('80 BPM'), findsOneWidget);
    expect(find.text('-- BPM'), findsNothing);

    await GetStorage().erase();
    await tester.pumpApp(const SizedBox.shrink());
    await tester.pump();
    await pumpHome(tester);
    expect(find.text('9000'), findsNothing);
    expect(find.text('80 BPM'), findsNothing);
  });
}
