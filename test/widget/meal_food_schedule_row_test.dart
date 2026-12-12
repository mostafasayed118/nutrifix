import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/widget/meal_food_schedule_row.dart';

import '../support/pump_app.dart';

const MealScheduleRowData _oats = MealScheduleRowData(
  image: 'assets/images/logo_1.png',
  foodName: 'Oats',
  timeLabel: '08:00',
);

Widget _row(int index) => MaterialApp(
      home: Scaffold(
        body: MealFoodScheduleRow(meal: _oats, index: index),
      ),
    );

Color? _backgroundColor(WidgetTester tester) {
  for (final container
      in tester.widgetList<Container>(find.byType(Container))) {
    final decoration = container.decoration;
    if (decoration is BoxDecoration && decoration.color != null) {
      return decoration.color;
    }
  }
  return null;
}

void main() {
  testWidgets('renders the meal name and time at an even index', (
    tester,
  ) async {
    await tester.pumpApp(_row(0));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Oats'), findsOneWidget);
    expect(find.text('08:00'), findsOneWidget);
    expect(
      _backgroundColor(tester),
      AppColorTheme.light.primaryColor4.withValues(alpha: 0.16),
    );
  });

  testWidgets('renders the meal name and time at an odd index', (
    tester,
  ) async {
    await tester.pumpApp(_row(1));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Oats'), findsOneWidget);
    expect(find.text('08:00'), findsOneWidget);
    expect(
      _backgroundColor(tester),
      AppColorTheme.light.primaryColor8.withValues(alpha: 0.25),
    );
  });
}
