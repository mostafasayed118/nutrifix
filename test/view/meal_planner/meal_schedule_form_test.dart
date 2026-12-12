import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_form_view.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_store.dart';
import 'package:nutrifix/view/meal_planner/models/meal_schedule_entry.dart';

import '../../support/pump_app.dart';
import '../../support/temp_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedAppStorage('meal_schedule_form');
  });

  setUp(() async {
    MealScheduleStore.instance.resetForTest();
    await AppStorage().erase();
  });
  tearDown(MealScheduleStore.instance.resetForTest);

  testWidgets('saving edits food, type and calories in place', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await MealScheduleStore.instance.load();
    final entry = MealScheduleEntry(
      id: MealScheduleStore.instance.nextId,
      date: DateTime(2026, 10, 21),
      mealType: 'Breakfast',
      foodName: 'Blueberry Pancake',
      calories: 230,
      done: true,
    );
    await MealScheduleStore.instance.add(entry);
    final stored = MealScheduleStore.instance.entries.single;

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
        builder: (context) => MealScheduleFormView(entry: stored),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final fields = find.byType(TextField);
    expect(tester.widget<TextField>(fields.at(0)).controller?.text,
        'Blueberry Pancake');
    expect(tester.widget<TextField>(fields.at(1)).controller?.text, '230');

    await tester.enterText(fields.at(0), 'Oat Bowl');
    await tester.enterText(fields.at(1), '180');
    await tester.runAsync(() async {
      await tester.tap(find.text('Save'));
      await Future<void>.delayed(const Duration(milliseconds: 400));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    final updated = MealScheduleStore.instance.entries;
    expect(updated, hasLength(1));
    expect(updated.single.id, stored.id);
    expect(updated.single.foodName, 'Oat Bowl');
    expect(updated.single.calories, 180);
    expect(updated.single.done, isTrue);
  });
}
