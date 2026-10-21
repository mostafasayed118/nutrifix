import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:fitness_workout_app_1/widget/setting_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('exposes a button label and a 48px tap target', (tester) async {
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SettingRow(
            icon: AppAssets.profileIcon,
            title: 'Personal Data',
            onPressed: () {},
          ),
        ),
      ),
    );

    expect(find.bySemanticsLabel('Personal Data'), findsOneWidget);
    expect(
      tester.getSize(find.byType(SettingRow)).height,
      greaterThanOrEqualTo(48),
    );

    handle.dispose();
  });
}
