import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/widget/setting_row.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('exposes a button label and a 48px tap target', (tester) async {
    final handle = tester.ensureSemantics();

    await tester.pumpApp(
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
