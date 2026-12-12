// P28: every tappable target that was below 48x48 dp gets a size assertion
// here. Sizes are measured with tester.getSize on the actual widgets at the
// smallest relevant surface. The scaled-switch case measures the rendered
// bounds instead, because Transform.scale does not change layout size.
import 'package:animated_toggle_switch/animated_toggle_switch.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/models/medicine.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/l10n/app_localizations_en.dart';
import 'package:nutrifix/view/home/widgets/activity_progress_header.dart';
import 'package:nutrifix/view/home/widgets/activity_target_card.dart';
import 'package:nutrifix/view/home/widgets/water_intake_card.dart';
import 'package:nutrifix/view/home/widgets/workout_progress_card.dart';
import 'package:nutrifix/view/home/workout_trend.dart';
import 'package:nutrifix/view/login_and_register/login_view.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_form_view.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_store.dart';
import 'package:nutrifix/view/meal_planner/models/meal_schedule_entry.dart';
import 'package:nutrifix/view/meal_planner/widgets/meal_planner_sections.dart';
import 'package:nutrifix/view/photo_progress/comparison_view.dart';
import 'package:nutrifix/view/photo_progress/models/progress_photo.dart';
import 'package:nutrifix/view/photo_progress/widgets/photo_progress_empty_state.dart';
import 'package:nutrifix/view/profile/widgets/notification_settings_card.dart';
import 'package:nutrifix/view/profile/widgets/profile_header.dart';
import 'package:nutrifix/view/reminder/medicine_details/medicine_details.dart';
import 'package:nutrifix/view/reminder/new_entry/select_time.dart';
import 'package:nutrifix/view/sleep_tracker/models/sleep_alarm.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_add_alarm_view.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_alarm_store.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_tracker_view.dart';
import 'package:nutrifix/view/sleep_tracker/widgets/sleep_alarm_card.dart';
import 'package:nutrifix/view/workout_tracker/add_schedule_view.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/widgets/workout_day_timeline.dart';
import 'package:nutrifix/widget/icon_title_next_row.dart';
import 'package:nutrifix/widget/interval_selection.dart';
import 'package:nutrifix/widget/normal_button.dart';
import 'package:nutrifix/widget/secondary_button.dart';
import 'package:nutrifix/widget/today_sleep_schedule_row.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/pump_app.dart';
import '../support/temp_storage.dart';

void _expectMin48(WidgetTester tester, Finder finder, String name) {
  expect(finder, findsWidgets, reason: '$name: target not found');
  final size = tester.getSize(finder.first);
  debugPrint(
    'P28TARGET $name: ${size.width.toStringAsFixed(1)}x${size.height.toStringAsFixed(1)}',
  );
  expect(
    size.width,
    greaterThanOrEqualTo(48),
    reason: '$name width ${size.width} < 48',
  );
  expect(
    size.height,
    greaterThanOrEqualTo(48),
    reason: '$name height ${size.height} < 48',
  );
}

Future<void> _pumpWidget(
  WidgetTester tester,
  Widget home, {
  Size surface = const Size(390, 844),
}) async {
  tester.view.physicalSize = surface;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpApp(
    keyedApp(home: Scaffold(body: SingleChildScrollView(child: home))),
  );
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedAppStorage('p28_touch_targets');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    SleepAlarmStore.instance.resetForTest();
    MealScheduleStore.instance.resetForTest();
    await AppStorage().erase();
  });
  tearDown(SleepAlarmStore.instance.resetForTest);

  testWidgets('SecondaryButton measures at least 48x48', (tester) async {
    await _pumpWidget(
      tester,
      SecondaryButton(onPress: () {}, icon: Icons.add),
    );
    _expectMin48(tester, find.byType(SecondaryButton), 'SecondaryButton');
  });

  testWidgets('proportional app bar buttons at 280dp width', (tester) async {
    await _pumpWidget(
      tester,
      Column(
        children: [
          appBarBackButton(onTap: () {}, screenWidth: 280),
          appBarMoreButton(onTap: () {}, screenWidth: 280),
        ],
      ),
      surface: const Size(280, 700),
    );
    final inkwells = find.byType(InkWell);
    _expectMin48(tester, inkwells.at(0), 'appBarBack-prop-280');
    _expectMin48(tester, inkwells.at(1), 'appBarMore-prop-280');
  });

  testWidgets('fixed app bar button still measures at least 48', (
    tester,
  ) async {
    await _pumpWidget(tester, appBarBackButton(onTap: () {}));
    _expectMin48(tester, find.byType(InkWell), 'appBarBack-fixed');
  });

  testWidgets('IconTitleNextRow compact and regular heights', (tester) async {
    await _pumpWidget(
      tester,
      IconTitleNextRow(
        icon: AppAssets.profileIcon,
        title: 'Bedtime',
        time: '10:30 PM',
        onPressed: () {},
        color: Colors.grey,
      ),
      surface: const Size(390, 700),
    );
    _expectMin48(tester, find.byType(InkWell), 'IconTitleNextRow-compact');
    await _pumpWidget(
      tester,
      IconTitleNextRow(
        icon: AppAssets.profileIcon,
        title: 'Bedtime',
        time: '10:30 PM',
        onPressed: () {},
        color: Colors.grey,
      ),
      surface: const Size(800, 700),
    );
    _expectMin48(tester, find.byType(InkWell), 'IconTitleNextRow-regular');
  });

  testWidgets('ProfileHeader edit button measures at least 48 high', (
    tester,
  ) async {
    await _pumpWidget(
      tester,
      ProfileHeader(initials: 'AB', displayName: 'Ahmed', onEdit: () {}),
    );
    _expectMin48(tester, find.byType(NormalButton), 'ProfileHeader-Edit');
  });

  testWidgets('bare NormalButton keeps its padded tap target', (tester) async {
    await _pumpWidget(
      tester,
      NormalButton(
        textColor: Colors.black,
        text: 'Check',
        onPressed: () {},
        backgroundColor: Colors.white,
        widthSize: 80,
        heightSize: 25,
        borderColor: Colors.black,
        fontSize: 14,
      ),
    );
    _expectMin48(tester, find.byType(NormalButton), 'NormalButton-bare-h25');
  });

  testWidgets('SleepTrackerView daily check button', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(SleepAlarmStore.instance.load);
    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: SleepTrackerView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    _expectMin48(tester, find.byType(NormalButton), 'SleepTracker-Check');
  });

  testWidgets('PhotoProgressEmptyState add button', (tester) async {
    await _pumpWidget(
      tester,
      PhotoProgressEmptyState(onAddPhoto: () {}),
    );
    _expectMin48(tester, find.byType(NormalButton), 'PhotoEmptyState-Add');
  });

  testWidgets('ComparisonView not-enough back button', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final photo = ProgressPhoto(
      id: 1,
      path: 'missing.png',
      date: DateTime(2026, 10, 1),
    );
    await tester.pumpApp(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: ComparisonView(before: photo, after: photo),
      ),
    );
    await tester.pump();
    _expectMin48(tester, find.byType(NormalButton), 'Comparison-Back');
  });

  testWidgets('ActivityTargetCard add hit area', (tester) async {
    await _pumpWidget(
      tester,
      ActivityTargetCard(
        waterLiters: '0.0',
        steps: '0',
        onAddTarget: () {},
      ),
    );
    _expectMin48(
      tester,
      find.byKey(const ValueKey('activity-target-add-hit')),
      'ActivityTarget-add-hit',
    );
  });

  testWidgets('ActivityTargetCard ring tap fires once', (tester) async {
    var calls = 0;
    await _pumpWidget(
      tester,
      ActivityTargetCard(
        waterLiters: '0.0',
        steps: '0',
        onAddTarget: () {
          calls++;
        },
      ),
    );
    final hit = find.byKey(const ValueKey('activity-target-add-hit'));
    expect(hit, findsOneWidget);
    final topLeft = tester.getTopLeft(hit);
    // Inside the 48x48 hit area but outside the visible 30x30 button.
    await tester.tapAt(topLeft + const Offset(4, 4));
    await tester.pump();
    expect(calls, 1, reason: 'ring tap should fire onAddTarget');
    // Center tap still fires exactly once (no double fire).
    await tester.tapAt(topLeft + const Offset(24, 24));
    await tester.pump();
    expect(calls, 2, reason: 'center tap should fire exactly once more');
  });

  testWidgets('WaterIntakeCard header tap area', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: Scaffold(
          body: SingleChildScrollView(
            child: WaterIntakeCard(textController: controller, width: 340),
          ),
        ),
      ),
      container: container,
    );
    await tester.pump();
    final header = find.ancestor(
      of: find.text(AppLocalizationsEn().waterIntake),
      matching: find.byType(GestureDetector),
    );
    _expectMin48(tester, header, 'WaterIntake-header');
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('forgot password tap area on the login screen', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.runAsync(
      () => container.read(storageProvider).ensureReady(),
    );
    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: LoginView(),
      ),
      container: container,
    );
    await tester.pump();
    final forgot = find.ancestor(
      of: find.text(AppLocalizationsEn().forgotPassword),
      matching: find.byType(GestureDetector),
    );
    _expectMin48(tester, forgot, 'Login-forgotPassword');
  });

  testWidgets('date picker rows in both schedule forms', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: AddScheduleView(date: DateTime(2026, 12, 9)),
      ),
    );
    await tester.pump();
    final workoutDate = find.ancestor(
      of: find.text('Wed, 09 December 2026'),
      matching: find.byType(InkWell),
    );
    _expectMin48(tester, workoutDate, 'AddSchedule-dateRow');

    final entry = MealScheduleEntry(
      id: 1,
      date: DateTime(2026, 12, 9),
      mealType: 'Breakfast',
      foodName: 'Oatmeal',
    );
    await tester.pumpApp(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: MealScheduleFormView(entry: entry),
      ),
    );
    await tester.pump();
    final mealDate = find.ancestor(
      of: find.text('Wed, 09 December 2026'),
      matching: find.byType(InkWell),
    );
    _expectMin48(tester, mealDate, 'MealSchedule-dateRow');
  });

  testWidgets('workout timeline pill tap area', (tester) async {
    await _pumpWidget(
      tester,
      WorkoutDayTimeline(
        entries: [
          WorkoutScheduleEntry(
            id: 1,
            date: DateTime(2026, 12, 9),
            hour: 10,
            minute: 0,
            title: 'Run',
          ),
        ],
        width: 320,
        onAddSchedule: () {},
        onEntryTap: (_) {},
        timeLabel: (_) => '10:00 AM',
      ),
      surface: const Size(390, 1200),
    );
    _expectMin48(tester, find.byType(InkWell).first, 'Timeline-pill');
  });

  testWidgets('meal planner meal-type filter dropdown', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await _pumpWidget(
      tester,
      MealPlannerTodayMealsSection(
        l10n: AppLocalizationsEn(),
        mediaWidth: 390,
        selectedMealType: 'All',
        onMealTypeChanged: (_) {},
        searchController: controller,
        onSearchChanged: (_) {},
        entries: const [],
        onToggleDone: (_) async {},
        onEdit: (_) async {},
        onDelete: (_) async {},
      ),
    );
    _expectMin48(
      tester,
      find.byType(DropdownButton<String>),
      'MealPlanner-filter',
    );
  });

  testWidgets('activity progress range dropdown', (tester) async {
    await _pumpWidget(
      tester,
      ActivityProgressHeader(
        target: 2000,
        monthly: false,
        onRangeChanged: (_) {},
      ),
      surface: const Size(800, 844),
    );
    _expectMin48(
      tester,
      find.byType(DropdownButton<String>),
      'ActivityProgress-range',
    );
  });

  testWidgets('workout progress range dropdown', (tester) async {
    await _pumpWidget(
      tester,
      const WorkoutProgressCard(
        monthly: false,
        trend: WorkoutTrend(
          labels: <String>['Monday', 'Tuesday'],
          values: <int>[1, 0],
          bucketStarts: <DateTime>[],
          usesCompletion: false,
        ),
        onRangeChanged: _ignoreRange,
        width: 800,
      ),
      surface: const Size(800, 1200),
    );
    _expectMin48(
      tester,
      find.byType(DropdownButton<String>),
      'WorkoutProgress-range',
    );
  });

  testWidgets('interval dropdown on a short screen', (tester) async {
    tester.view.physicalSize = const Size(800, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      keyedApp(home: const Scaffold(body: IntervalSelection())),
    );
    await tester.pump();
    _expectMin48(
      tester,
      find.byType(DropdownButton<int>),
      'IntervalDropdown-568',
    );
  });

  testWidgets('notification settings toggle', (tester) async {
    await _pumpWidget(
      tester,
      NotificationSettingsCard(enabled: true, onChanged: (_) {}),
    );
    _expectMin48(
      tester,
      find.byType(CustomAnimatedToggleSwitch<bool>),
      'NotificationSettings-toggle',
    );
  });

  testWidgets('today sleep schedule toggle hit area', (tester) async {
    await _pumpWidget(
      tester,
      const TodaySleepScheduleRow(
        sObj: TodaySleepScheduleData(
          name: 'Alarm',
          time: '10:00 PM',
          duration: '8h',
        ),
      ),
    );
    _expectMin48(
      tester,
      find.byKey(const ValueKey('today-sleep-toggle-hit')),
      'TodaySleep-toggle-hit',
    );
  });

  testWidgets('sleep alarm vibrate toggle hit area', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(SleepAlarmStore.instance.load);
    await tester.pumpApp(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: SleepAddAlarmView(date: DateTime(2026, 12, 9)),
      ),
    );
    await tester.pump();
    _expectMin48(
      tester,
      find.byKey(const ValueKey('sleep-vibrate-toggle-hit')),
      'SleepVibrate-toggle-hit',
    );
  });

  testWidgets('sleep alarm card switch rendered size', (tester) async {
    await _pumpWidget(
      tester,
      SleepAlarmCard(
        alarm: SleepAlarm(
          id: 1,
          bedHour: 22,
          bedMinute: 0,
          wakeHour: 6,
          wakeMinute: 0,
          days: const [1, 2, 3, 4, 5, 6, 7],
          enabled: true,
        ),
        onToggle: (_) {},
        onEdit: () {},
        onDelete: () {},
      ),
    );
    final sw = find.byType(Switch);
    expect(sw, findsOneWidget);
    final topLeft = tester.getTopLeft(sw);
    final bottomRight = tester.getBottomRight(sw);
    final width = bottomRight.dx - topLeft.dx;
    final height = bottomRight.dy - topLeft.dy;
    debugPrint(
      'P28TARGET SleepAlarmCard-Switch-rendered: ${width.toStringAsFixed(1)}x${height.toStringAsFixed(1)}',
    );
    expect(width, greaterThanOrEqualTo(48), reason: 'Switch width < 48');
    expect(height, greaterThanOrEqualTo(48), reason: 'Switch height < 48');
  });

  testWidgets('MedicineDetails edit and delete buttons at 640dp height', (
    tester,
  ) async {
    // Height 640 is the small-screen case: the old proportional height
    // (0.07 * 640 = 44.8) was below 48. Width 800 avoids unrelated
    // text-overflow noise from the test font in the info sections.
    tester.view.physicalSize = const Size(800, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: MedicineDetails(
          Medicine(
            notificationIDs: <dynamic>[1],
            medicineName: 'Aspirin',
            dosage: 1,
            medicineType: 'Bottle',
            startTime: '0800',
            interval: 24,
          ),
        ),
      ),
    );
    await tester.pump();
    final editButton = find.widgetWithText(
      TextButton,
      AppLocalizationsEn().profileEditButton,
    );
    await tester.ensureVisible(editButton.first);
    await tester.pump();
    _expectMin48(tester, editButton, 'MedicineDetails-Edit-640h');
    final deleteButton = find.widgetWithText(
      TextButton,
      AppLocalizationsEn().delete,
    );
    await tester.ensureVisible(deleteButton.first);
    await tester.pump();
    _expectMin48(tester, deleteButton, 'MedicineDetails-Delete-640h');
  });

  testWidgets('SelectTime button at 640dp height', (tester) async {
    // Old height: 0.07 * 640 box minus 0.02 * 640 top padding left the
    // TextButton only 32dp high.
    tester.view.physicalSize = const Size(390, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: Scaffold(body: Center(child: SelectTime())),
      ),
      container: container,
    );
    await tester.pump();
    _expectMin48(
      tester,
      find.byType(TextButton),
      'SelectTime-TextButton-640h',
    );
  });
}

void _ignoreRange(bool _) {}
