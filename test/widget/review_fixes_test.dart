import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/widget/setting_row.dart';
import 'package:nutrifix/widget/today_target_cell.dart';

import '../support/pump_app.dart';

void main() {
  group('Review fixes C2/C3/C4/I1', () {
    testWidgets('TodayTargetCell grows at 360x800 @1.5 (minHeight, no clip)',
        (t) async {
      t.view.physicalSize = const Size(360, 800);
      t.view.devicePixelRatio = 1.0;
      addTearDown(t.view.reset);
      await t.pumpApp(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              width: 400,
              child: MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(1.5)),
                child: Scaffold(
                  body: TodayTargetCell(
                    icon: 'assets/images/latest_workout_2.png',
                    value: '5000',
                    title: 'خطوة في اليوم الواحد',
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull);
      final size = t.getSize(find.byType(TodayTargetCell));
      expect(size.height, greaterThanOrEqualTo(120));
    });

    testWidgets('SettingRow compact keeps large sizes (icon 30, font 16)',
        (t) async {
      t.view.physicalSize = const Size(360, 800);
      t.view.devicePixelRatio = 1.0;
      addTearDown(t.view.reset);
      await t.pumpApp(
        MaterialApp(
          home: Scaffold(
            body: SettingRow(
              icon: 'assets/images/latest_workout_2.png',
              title: 'Profile',
              onPressed: () {},
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull);
      final textWidget = t.widget<Text>(find.text('Profile'));
      expect(textWidget.style?.fontSize, 16);
    });

    test(
        'grep: WhatTrainRow + GeneratePlans have no fixed-height outer SizedBox',
        () {
      for (final path in [
        'lib/widget/what_train_row.dart',
        'lib/widget/generate_plans.dart',
      ]) {
        final src = File(path).readAsStringSync();
        // The removed outer box shape: SizedBox(width: X, height: Y, child:
        // NormalButton(...)). Inner NormalButton heightSize stays.
        expect(
          src.contains('height: smallScreenButtonHeight,'),
          isFalse,
          reason: '$path still caps button height via SizedBox',
        );
      }
    });

    test('grep: SelectView scrolls (landscape-safe)', () {
      final src = File('lib/view/main_tab/select_view.dart').readAsStringSync();
      expect(src.contains('SingleChildScrollView'), isTrue);
      expect(src.contains('CenteredContent'), isTrue);
    });
  });
}
