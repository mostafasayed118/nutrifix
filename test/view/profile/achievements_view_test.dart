import 'dart:io';

import 'package:nutrifix/core/controller/water_controller.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_store.dart';
import 'package:nutrifix/view/profile/achievements_view.dart';
import 'package:nutrifix/view/sleep_tracker/models/sleep_alarm.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_alarm_store.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../support/temp_storage.dart';
import '../../support/pump_app.dart';

const MethodChannel _pathProviderChannel = MethodChannel(
  'plugins.flutter.io/path_provider',
);

Future<void> _loadStores() async {
  await WorkoutScheduleStore.load();
  await MealScheduleStore.load();
  await SleepAlarmStore.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      _pathProviderChannel,
      (call) async => Directory.systemTemp.path,
    );
    await initIsolatedGetStorage('achievements_view');
  });

  setUp(() async {
    await GetStorage().erase();
    Get.reset();
    WorkoutScheduleStore.resetForTest();
    MealScheduleStore.resetForTest();
    SleepAlarmStore.resetForTest();
  });

  tearDown(() {
    WorkoutScheduleStore.resetForTest();
    MealScheduleStore.resetForTest();
    SleepAlarmStore.resetForTest();
  });

  testWidgets('shows the empty state when nothing is unlocked', (tester) async {
    await tester.runAsync(_loadStores);

    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: AchievementsView(),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Achievements'), findsOneWidget);
    expect(find.text('No achievements yet — keep going!'), findsOneWidget);
    expect(find.text('Locked'), findsNWidgets(5));
  });

  testWidgets('unlocks First Workout when today has an entry', (tester) async {
    await tester.runAsync(_loadStores);
    final now = DateTime.now();
    await WorkoutScheduleStore.add(
      WorkoutScheduleEntry(
        id: 1,
        date: DateTime(now.year, now.month, now.day),
        hour: 9,
        minute: 0,
        title: 'Push Day',
      ),
    );

    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: AchievementsView(),
      ),
    );
    await tester.pumpAndSettle();

    final tile = find.ancestor(
      of: find.text('First Workout'),
      matching: find.byType(ListTile),
    );
    expect(
      find.descendant(of: tile, matching: find.text('Unlocked')),
      findsOneWidget,
    );
    expect(find.text('No achievements yet — keep going!'), findsNothing);
  });

  testWidgets('hydration unlocks at the 2000 ml daily goal', (tester) async {
    await tester.runAsync(_loadStores);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(waterProvider.notifier).setWaterIntake(7); // 1750 ml.

    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: AchievementsView(),
      ),
      container: container,
    );
    await tester.pumpAndSettle();

    final lockedTile = find.ancestor(
      of: find.text('Hydration'),
      matching: find.byType(ListTile),
    );
    expect(
      find.descendant(of: lockedTile, matching: find.text('Locked')),
      findsOneWidget,
    );

    container.read(waterProvider.notifier).setWaterIntake(8); // 2000 ml.
    await tester.pumpApp(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: AchievementsView(key: UniqueKey()),
      ),
      container: container,
    );
    await tester.pumpAndSettle();

    final unlockedTile = find.ancestor(
      of: find.text('Hydration'),
      matching: find.byType(ListTile),
    );
    expect(
      find.descendant(of: unlockedTile, matching: find.text('Unlocked')),
      findsOneWidget,
    );
    expect(find.text('No achievements yet — keep going!'), findsNothing);
  });

  testWidgets('sleep planner unlocks for any saved alarm, even disabled', (
    tester,
  ) async {
    await tester.runAsync(_loadStores);
    await SleepAlarmStore.add(
      SleepAlarm(
        id: 1,
        bedHour: 22,
        bedMinute: 0,
        wakeHour: 6,
        wakeMinute: 0,
        enabled: false,
      ),
    );

    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: AchievementsView(),
      ),
    );
    await tester.pumpAndSettle();

    final tile = find.ancestor(
      of: find.text('Sleep Planner'),
      matching: find.byType(ListTile),
    );
    expect(
      find.descendant(of: tile, matching: find.text('Unlocked')),
      findsOneWidget,
    );
    expect(find.text('No achievements yet — keep going!'), findsNothing);
  });
}
