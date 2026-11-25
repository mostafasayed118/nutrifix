import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/river_calories/new/bindings/app_binding.dart';
import 'package:fitness_workout_app_1/river_calories/new/views/home_view.dart';
import 'package:fitness_workout_app_1/view/home/home_view.dart';
import 'package:fitness_workout_app_1/view/main_tab/select_view.dart';
import 'package:fitness_workout_app_1/view/meal_planner/meal_planner_view.dart';
import 'package:fitness_workout_app_1/view/photo_progress/photo_progress_view.dart';
import 'package:fitness_workout_app_1/view/reminder/home_page_reminder.dart';
import 'package:fitness_workout_app_1/view/sleep_tracker/sleep_tracker_view.dart';
import 'package:fitness_workout_app_1/view/workout_tracker/workout_tracker_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import '../../support/temp_storage.dart';

const _englishTitles = <String>[
  'Home',
  'Workout Tracker',
  'Meal Planner',
  'Sleep Tracker',
  'Progress Tracker',
  'Calories Estimation',
  'Reminder',
];

const _englishDescriptions = <String>[
  'Your daily activity summary and metabolic overview',
  'Personalized training plans and exercise logging',
  'Custom nutrition targets and dietary schedule',
  'Rest analysis and recovery metrics',
  'Biometric benchmarks and milestone graphs',
  'Precision energy intake and expenditure calculation',
  'Scheduled alerts for meals, water and workouts',
];

const _icons = <IconData>[
  Icons.space_dashboard,
  Icons.fitness_center,
  Icons.restaurant_menu,
  Icons.bedtime,
  Icons.insights,
  Icons.local_fire_department,
  Icons.notifications_active,
];

const _arabicTitles = <String>[
  'الرئيسية',
  'متتبع التمارين',
  'مخطط الوجبات',
  'متتبع النوم',
  'متتبع التقدم',
  'تقدير السعرات',
  'تذكير',
];

const _arabicDescriptions = <String>[
  'ملخص نشاطك اليومي ونظرة عامة على أيضك',
  'خطط تدريب مخصصة وتسجيل التمارين',
  'أهداف تغذية مخصصة وجدول غذائي',
  'تحليل الراحة ومؤشرات التعافي',
  'معايير حيوية ورسوم بيانية لمحطات التقدم',
  'حساب دقيق للطاقة المكتسبة والمستهلكة',
  'تنبيهات مجدولة للوجبات والماء والتمارين',
];

class _RouteRecorder extends NavigatorObserver {
  final List<Route<dynamic>> pushed = <Route<dynamic>>[];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushed.add(route);
  }
}

Widget _app({required NavigatorObserver observer, required Locale locale}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const <Locale>[Locale('en'), Locale('ar')],
    navigatorObservers: <NavigatorObserver>[observer],
    home: const SelectView(),
  );
}

Future<void> _pumpAt(
  WidgetTester tester, {
  required Size size,
  required Locale locale,
  required NavigatorObserver observer,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app(observer: observer, locale: locale));
  await tester.pump();
}

void main() {
  setUpAll(() => initIsolatedGetStorage('select_view_test'));
  setUp(() {
    Get.reset();
    AppBindingNew().dependencies();
    AppColor.isDark = false;
  });
  tearDown(() {
    Get.reset();
    AppColor.isDark = false;
  });

  testWidgets('renders seven localized feature cards in order', (tester) async {
    final observer = _RouteRecorder();
    await _pumpAt(
      tester,
      size: const Size(390, 844),
      locale: const Locale('en'),
      observer: observer,
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Select Page'), findsNothing);

    for (var i = 0; i < _englishTitles.length; i++) {
      expect(find.text(_englishTitles[i]), findsOneWidget,
          reason: 'card ${i + 1} title');
      expect(find.text(_englishDescriptions[i]), findsOneWidget,
          reason: 'card ${i + 1} description');
      expect(find.byIcon(_icons[i]), findsOneWidget,
          reason: 'card ${i + 1} icon');
    }
  });

  testWidgets('every card pushes its original destination', (tester) async {
    final observer = _RouteRecorder();
    await _pumpAt(
      tester,
      size: const Size(390, 844),
      locale: const Locale('en'),
      observer: observer,
    );

    final expected = <Type>[
      HomeView,
      WorkoutTrackerView,
      MealPlannerView,
      SleepTrackerView,
      PhotoProgressView,
      HomeViewNew,
      HomePageReminder,
    ];
    final context = tester.element(find.byType(SelectView));
    observer.pushed.clear();

    for (var i = 0; i < _englishTitles.length; i++) {
      final ink = tester.widget<InkWell>(
        find.ancestor(
          of: find.text(_englishTitles[i]),
          matching: find.byType(InkWell),
        ),
      );
      ink.onTap!();
      final route = observer.pushed.last as MaterialPageRoute<dynamic>;
      expect(route.builder(context).runtimeType, expected[i],
          reason: 'card ${i + 1} destination');
    }
    expect(observer.pushed.length, 7);
  });

  for (final entry in <MapEntry<String, Size>>[
    const MapEntry<String, Size>('compact', Size(390, 844)),
    const MapEntry<String, Size>('expanded', Size(1280, 800)),
  ]) {
    for (final dark in <bool>[false, true]) {
      testWidgets(
          'renders without overflow at ${entry.key} '
          '${dark ? 'dark' : 'light'}', (tester) async {
        AppColor.isDark = dark;
        final observer = _RouteRecorder();
        await _pumpAt(
          tester,
          size: entry.value,
          locale: const Locale('en'),
          observer: observer,
        );

        expect(tester.takeException(), isNull);
        expect(find.text('Explore'), findsOneWidget);
        for (final title in _englishTitles) {
          expect(find.text(title), findsOneWidget);
        }
      });
    }
  }

  testWidgets('Arabic locale renders RTL titles and descriptions',
      (tester) async {
    final observer = _RouteRecorder();
    await _pumpAt(
      tester,
      size: const Size(390, 844),
      locale: const Locale('ar'),
      observer: observer,
    );

    expect(tester.takeException(), isNull);
    expect(find.text('استكشف'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(SelectView))),
      TextDirection.rtl,
    );
    for (var i = 0; i < _arabicTitles.length; i++) {
      expect(find.text(_arabicTitles[i]), findsOneWidget,
          reason: 'Arabic card ${i + 1} title');
      expect(find.text(_arabicDescriptions[i]), findsOneWidget,
          reason: 'Arabic card ${i + 1} description');
    }
  });
}
