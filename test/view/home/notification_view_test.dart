import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/notification/local_notification_service.dart';
import 'package:fitness_workout_app_1/view/home/notification_view.dart';
import 'package:fitness_workout_app_1/widget/notification_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Future<void> _pumpNotificationView(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    const GetMaterialApp(
      locale: Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: [Locale('en'), Locale('ar')],
      home: NotificationView(),
    ),
  );
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows an empty state when no notifications were received',
      (tester) async {
    await _pumpNotificationView(tester);

    expect(find.text('No notifications yet'), findsOneWidget);
    expect(find.byType(NotificationRow), findsNothing);
  });

  testWidgets('renders notifications received from the service stream',
      (tester) async {
    await _pumpNotificationView(tester);

    LocalNotificationService.streamController.add(
      const NotificationResponse(
        notificationResponseType: NotificationResponseType.selectedNotification,
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byType(NotificationRow), findsOneWidget);
  });
}
