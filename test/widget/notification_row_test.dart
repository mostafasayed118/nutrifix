import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/widget/notification_row.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('renders title and time without a dead overflow button', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(600, 400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      const MaterialApp(
        home: Scaffold(
          body: NotificationRow(
            nObj: NotificationRowData(
              image: 'assets/images/Workout_1.png',
              title: 'Medicine reminder',
              time: '08:00',
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Medicine reminder'), findsOneWidget);
    expect(find.text('08:00'), findsOneWidget);
    expect(find.byType(IconButton), findsNothing);
  });
}
