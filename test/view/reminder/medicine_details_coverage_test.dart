import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/core/models/medicine.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/reminder/medicine_details/medicine_details.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/temp_storage.dart';
import '../../support/pump_app.dart';

Medicine _aspirin() => Medicine(
      notificationIDs: <dynamic>[1],
      medicineName: 'Aspirin',
      dosage: 1,
      medicineType: 'Bottle',
      startTime: '0800',
      interval: 24,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedAppStorage('medicine_details_coverage');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    registerAppDependencies();
    await AppStorage().erase();
  });

  testWidgets('renders the saved medicine details', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));

    await tester.pumpApp(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: MedicineDetails(_aspirin()),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.details), findsOneWidget);
    expect(find.text('Aspirin'), findsOneWidget);
    expect(find.text('1 mg'), findsOneWidget);
    expect(find.text('Bottle'), findsOneWidget);
    expect(
      find.text(
        l10n.reminderDoseIntervalInfo('24', l10n.reminderOneTimeADay),
      ),
      findsOneWidget,
    );
    expect(find.text('08:00'), findsOneWidget);
    expect(find.text(AppStrings.delete), findsOneWidget);
  });

  testWidgets('shows the localized medicine type in Arabic', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final ar = await AppLocalizations.delegate.load(const Locale('ar'));

    await tester.pumpApp(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: MedicineDetails(
          Medicine(
            notificationIDs: <dynamic>[1],
            medicineName: 'Aspirin',
            dosage: 1,
            medicineType: 'Pill',
            startTime: '0800',
            interval: 24,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text(ar.pills), findsOneWidget);
    expect(find.text('Pill'), findsNothing);
  });

  testWidgets('Delete opens the confirmation dialog', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: MedicineDetails(_aspirin()),
      ),
    );
    await tester.pump();

    await tester.tap(find.text(AppStrings.delete));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.deleteThisReminder), findsOneWidget);
    expect(find.text(AppStrings.cancel), findsOneWidget);
    expect(find.text(AppStrings.ok), findsOneWidget);
  });
}
