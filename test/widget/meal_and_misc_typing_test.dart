import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/meal_planner/models/meal_catalog_item.dart';
import 'package:nutrifix/widget/exercises_row.dart';
import 'package:nutrifix/widget/find_eat_cell.dart';
import 'package:nutrifix/widget/latest_activity_row.dart';
import 'package:nutrifix/widget/meal_category_cell.dart';
import 'package:nutrifix/widget/meal_recommend_cell.dart';
import 'package:nutrifix/widget/notification_row.dart';
import 'package:nutrifix/widget/nutritions_row.dart';
import 'package:nutrifix/widget/popular_meal_row.dart';
import 'package:nutrifix/widget/today_sleep_schedule_row.dart';

import '../support/pump_app.dart';

Widget _host(Widget home) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: Scaffold(body: SingleChildScrollView(child: home)),
  );
}

const _img = 'assets/images/bed.png';

Future<void> _pump(WidgetTester tester, Widget widget) async {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpApp(_host(widget));
  await tester.pump();
  // The nutrition progress bar animates over 5s; advance past it so no
  // timer is left pending at teardown.
  await tester.pump(const Duration(seconds: 6));
}

void main() {
  group('ExercisesRow typing', () {
    testWidgets('renders a complete typed model', (tester) async {
      await _pump(
        tester,
        ExercisesRow(
          eObj: const ExercisesRowData(
            image: _img,
            title: 'Squats',
            value: '15x',
          ),
          onPressed: () {},
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Squats'), findsOneWidget);
      expect(find.text('15x'), findsOneWidget);
    });

    testWidgets('renders an empty model without null text', (tester) async {
      await _pump(
        tester,
        ExercisesRow(eObj: const ExercisesRowData(), onPressed: () {}),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('null'), findsNothing);
    });
  });

  group('NotificationRow typing', () {
    testWidgets('renders a complete typed model', (tester) async {
      await _pump(
        tester,
        const NotificationRow(
          nObj: NotificationRowData(
            image: _img,
            title: 'Medicine reminder',
            body: 'Take your pill',
            time: '08:00',
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Medicine reminder'), findsOneWidget);
      expect(find.text('Take your pill'), findsOneWidget);
      expect(find.text('08:00'), findsOneWidget);
    });

    testWidgets('renders an empty model without null text', (tester) async {
      await _pump(
        tester,
        const NotificationRow(nObj: NotificationRowData()),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('null'), findsNothing);
    });
  });

  group('TodaySleepScheduleRow typing', () {
    testWidgets('renders a complete typed model', (tester) async {
      await _pump(
        tester,
        const TodaySleepScheduleRow(
          sObj: TodaySleepScheduleData(
            image: _img,
            name: 'Bedtime',
            time: '10/12/2026 10:30 PM',
            duration: '8h',
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Bedtime'), findsOneWidget);
      expect(find.text('8h'), findsOneWidget);
    });

    testWidgets('renders an empty model without null text', (tester) async {
      await _pump(
        tester,
        const TodaySleepScheduleRow(sObj: TodaySleepScheduleData()),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('null'), findsNothing);
    });
  });

  group('NutritionRow typing', () {
    testWidgets('renders a complete typed model', (tester) async {
      await _pump(
        tester,
        const NutritionRow(
          nObj: NutritionRowData(
            title: 'Calories',
            image: _img,
            value: 450,
            unitName: 'kcal',
            maxValue: 2000,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Calories'), findsOneWidget);
      expect(find.text('450 kcal'), findsOneWidget);
    });

    testWidgets('renders an empty model without null text', (tester) async {
      await _pump(tester, const NutritionRow(nObj: NutritionRowData()));
      expect(tester.takeException(), isNull);
      expect(find.textContaining('null'), findsNothing);
    });
  });

  group('LatestActivityRow typing', () {
    testWidgets('renders a complete typed model', (tester) async {
      await _pump(
        tester,
        const LatestActivityRow(
          wObj: LatestActivityData(
            image: _img,
            title: 'Morning run',
            time: '5 mins ago',
            kcal: '230',
            duration: '30',
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Morning run'), findsOneWidget);
      expect(find.text('5 mins ago'), findsOneWidget);
      expect(find.textContaining('230 kCal'), findsOneWidget);
    });

    testWidgets('renders an empty model without null text', (tester) async {
      await _pump(
        tester,
        const LatestActivityRow(wObj: LatestActivityData()),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('null'), findsNothing);
    });
  });

  group('PopularMealRow typing', () {
    testWidgets('renders a complete typed model', (tester) async {
      await _pump(
        tester,
        const PopularMealRow(
          mObj: MealCatalogItem(
            image: _img,
            name: 'Blueberry Pancake',
            size: 'Medium',
            time: '30 mins',
            kcal: '230 kCal',
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Blueberry Pancake'), findsOneWidget);
      expect(find.text('Medium | 30 mins | 230 kCal'), findsOneWidget);
    });

    testWidgets('renders an empty model without null text', (tester) async {
      await _pump(
        tester,
        const PopularMealRow(mObj: MealCatalogItem()),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('null'), findsNothing);
    });
  });

  group('MealRecommendCell typing', () {
    testWidgets('renders a complete typed model', (tester) async {
      await _pump(
        tester,
        MealRecommendCell(
          index: 0,
          fObj: const MealCatalogItem(
            image: _img,
            name: 'Honey Pancake',
            size: 'Easy',
            time: '30 mins',
            kcal: '180 kCal',
          ),
          onPressed: () {},
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Honey Pancake'), findsOneWidget);
      expect(find.text('Easy | 30 mins | 180 kCal'), findsOneWidget);
    });

    testWidgets('renders an empty model without null text', (tester) async {
      await _pump(
        tester,
        MealRecommendCell(
          index: 0,
          fObj: const MealCatalogItem(),
          onPressed: () {},
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('null'), findsNothing);
    });
  });

  group('MealCategoryCell typing', () {
    testWidgets('renders a complete typed model', (tester) async {
      await _pump(
        tester,
        const SizedBox(
          height: 120,
          child: MealCategoryCell(
            index: 0,
            cObj: MealCatalogItem(image: _img, name: 'Salad'),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Salad'), findsOneWidget);
    });

    testWidgets('renders an empty model without null text', (tester) async {
      await _pump(
        tester,
        const SizedBox(
          height: 120,
          child: MealCategoryCell(index: 0, cObj: MealCatalogItem()),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('null'), findsNothing);
    });
  });

  group('FindEatCell typing', () {
    testWidgets('renders a complete typed model', (tester) async {
      await _pump(
        tester,
        FindEatCell(
          index: 0,
          fObj: const MealCatalogItem(
            image: _img,
            name: 'Breakfast',
            number: '4 Foods',
          ),
          onSelect: () {},
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Breakfast'), findsOneWidget);
      expect(find.text('4 Foods'), findsOneWidget);
    });

    testWidgets('renders an empty model without null text', (tester) async {
      await _pump(
        tester,
        FindEatCell(
          index: 0,
          fObj: const MealCatalogItem(),
          onSelect: () {},
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('null'), findsNothing);
    });
  });
}
