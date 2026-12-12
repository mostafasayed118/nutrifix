import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/workout_tracker/add_schedule_view.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_store.dart';

import '../../support/pump_app.dart';
import '../../support/temp_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedAppStorage('add_schedule_edit');
  });

  setUp(() async {
    WorkoutScheduleStore.instance.resetForTest();
    await AppStorage().erase();
  });
  tearDown(WorkoutScheduleStore.instance.resetForTest);

  Future<WorkoutScheduleEntry> seedEntry() async {
    await WorkoutScheduleStore.instance.load();
    final entry = WorkoutScheduleEntry(
      id: WorkoutScheduleStore.instance.nextId,
      date: DateTime(2026, 10, 21),
      hour: 18,
      minute: 45,
      title: 'Upper Body Workout',
      done: true,
      caloriesKcal: 210,
    );
    await WorkoutScheduleStore.instance.add(entry);
    return WorkoutScheduleStore.instance.entries.single;
  }

  testWidgets('editing pre-fills the title and updates in place', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final entry = await seedEntry();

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
        builder: (context) => AddScheduleView(date: entry.date, entry: entry),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final field = find.byType(TextField).first;
    expect(
        tester.widget<TextField>(field).controller?.text, 'Upper Body Workout');

    await tester.enterText(field, 'Lower Body Blast');
    await tester.runAsync(() async {
      await tester.tap(find.text('Save'));
      await Future<void>.delayed(const Duration(milliseconds: 400));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    final stored = WorkoutScheduleStore.instance.entries;
    expect(stored, hasLength(1));
    expect(stored.single.id, entry.id);
    expect(stored.single.title, 'Lower Body Blast');
    expect(stored.single.done, isTrue);
    expect(stored.single.caloriesKcal, 210);
  });
}
