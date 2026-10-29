import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/notification/local_notification_service.dart';
import 'package:fitness_workout_app_1/view/home/notification_view.dart';
import 'package:fitness_workout_app_1/widget/notification_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

const _tap = NotificationResponse(
  notificationResponseType: NotificationResponseType.selectedNotification,
);

Future<void> _pumpNotificationView(
  WidgetTester tester, {
  double height = 1200,
}) async {
  tester.view.physicalSize = Size(800, height);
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

  setUp(LocalNotificationService.clearHistory);
  tearDown(LocalNotificationService.clearHistory);

  testWidgets('shows an empty state when no notifications were received',
      (tester) async {
    await _pumpNotificationView(tester);

    expect(find.text('No notifications yet'), findsOneWidget);
    expect(find.byType(NotificationRow), findsNothing);
  });

  testWidgets('renders a notification received while the screen is open',
      (tester) async {
    await _pumpNotificationView(tester);

    LocalNotificationService.onTap(_tap);
    await tester.pump();

    expect(find.byType(NotificationRow), findsOneWidget);
  });

  testWidgets('shows a notification received before the screen opened',
      (tester) async {
    LocalNotificationService.onTap(_tap);

    await _pumpNotificationView(tester);

    expect(find.byType(NotificationRow), findsOneWidget);
  });

  testWidgets('keeps the history after leaving and reopening the screen',
      (tester) async {
    await _pumpNotificationView(tester);
    LocalNotificationService.onTap(_tap);
    await tester.pump();
    expect(find.byType(NotificationRow), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await _pumpNotificationView(tester);

    expect(find.byType(NotificationRow), findsOneWidget);
  });

  testWidgets('caps the history at 20 notifications', (tester) async {
    for (var i = 0; i < 21; i++) {
      LocalNotificationService.onTap(_tap);
    }

    await _pumpNotificationView(tester, height: 2400);

    expect(LocalNotificationService.history.value, hasLength(20));
    expect(find.byType(NotificationRow), findsNWidgets(20));
  });
}
