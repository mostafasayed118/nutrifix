import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/services/device_profile.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/notification/local_notification_service.dart';
import 'package:nutrifix/view/home/notification_view.dart';
import 'package:nutrifix/widget/notification_row.dart';

import '../../support/pump_app.dart';
import '../../support/temp_storage.dart';

const _tap = NotificationResponse(
  notificationResponseType: NotificationResponseType.selectedNotification,
);

const _hiberNote = 'Reminders can arrive late on this phone';
const _hiberNoteKey = 'hiberNoteDismissed';

/// The layout cases have to measure the font users see; the test font is
/// monospaced and much wider, which reports overflows that never ship.
Future<void> _loadPoppins() async {
  final loader = FontLoader('Poppins');
  for (final file in const [
    'assets/font/Poppins-Regular.ttf',
    'assets/font/Poppins-Medium.ttf',
    'assets/font/Poppins-Bold.ttf',
  ]) {
    final bytes = File(file).readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

Future<void> _pumpNotificationView(
  WidgetTester tester, {
  double width = 800,
  double height = 1200,
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpApp(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: const NotificationView(),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedAppStorage('notification_view');
    await _loadPoppins();
  });

  setUp(() async {
    await AppStorage().erase();
    DeviceProfile.manufacturerLoader = () async => null;
    DeviceProfile.settingsOpener = null;
    LocalNotificationService.clearHistory();
  });

  tearDown(() {
    DeviceProfile.manufacturerLoader = null;
    DeviceProfile.settingsOpener = null;
    LocalNotificationService.clearHistory();
  });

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

  testWidgets('shows the recorded title and body of a medicine tap',
      (tester) async {
    LocalNotificationService.onTap(
      const NotificationResponse(
        id: 5,
        payload: '{"kind":"medicine","title":"Medicine reminder: Aspirin",'
            '"body":"Take with food"}',
        notificationResponseType: NotificationResponseType.selectedNotification,
      ),
    );

    await _pumpNotificationView(tester);

    expect(find.text('Medicine reminder: Aspirin'), findsOneWidget);
    expect(find.text('Take with food'), findsOneWidget);
  });

  testWidgets('keeps the history after leaving and reopening the screen',
      (tester) async {
    await _pumpNotificationView(tester);
    LocalNotificationService.onTap(_tap);
    await tester.pump();
    expect(find.byType(NotificationRow), findsOneWidget);

    await tester.pumpApp(const SizedBox.shrink());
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

  testWidgets('warns about deferred reminders on a Transsion phone',
      (tester) async {
    DeviceProfile.manufacturerLoader = () async => 'Infinix';

    await _pumpNotificationView(tester);
    await tester.pumpAndSettle();

    expect(find.text(_hiberNote), findsOneWidget);
  });

  testWidgets('stays quiet on phones that do not freeze the app',
      (tester) async {
    DeviceProfile.manufacturerLoader = () async => 'samsung';

    await _pumpNotificationView(tester);
    await tester.pumpAndSettle();

    expect(find.text(_hiberNote), findsNothing);
  });

  testWidgets('stays quiet when the manufacturer is unknown', (tester) async {
    await _pumpNotificationView(tester);
    await tester.pumpAndSettle();

    expect(find.text(_hiberNote), findsNothing);
  });

  testWidgets('dismissing the warning hides it for good', (tester) async {
    DeviceProfile.manufacturerLoader = () async => 'TECNO';

    await _pumpNotificationView(tester);
    await tester.pumpAndSettle();
    expect(find.text(_hiberNote), findsOneWidget);

    await tester.tap(find.text('Dismiss'));
    await tester.pumpAndSettle();

    expect(find.text(_hiberNote), findsNothing);
    expect(AppStorage().read<bool>(_hiberNoteKey), isTrue);

    await tester.pumpApp(const SizedBox.shrink());
    await _pumpNotificationView(tester);
    await tester.pumpAndSettle();

    expect(find.text(_hiberNote), findsNothing);
  });

  testWidgets('the open-settings action reaches the platform', (tester) async {
    DeviceProfile.manufacturerLoader = () async => 'itel';
    var opened = 0;
    DeviceProfile.settingsOpener = () async => opened++;

    await _pumpNotificationView(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();

    expect(opened, 1);
  });

  testWidgets('the warning and the history fit a small phone', (tester) async {
    DeviceProfile.manufacturerLoader = () async => 'Infinix';
    LocalNotificationService.onTap(_tap);

    await _pumpNotificationView(tester, width: 360, height: 640);
    await tester.pumpAndSettle();

    expect(find.text(_hiberNote), findsOneWidget);
    expect(find.byType(NotificationRow), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the warning survives 2.0 text scale on a small phone',
      (tester) async {
    DeviceProfile.manufacturerLoader = () async => 'Infinix';
    LocalNotificationService.onTap(_tap);

    await _pumpNotificationView(
      tester,
      width: 360,
      height: 640,
      textScale: 2.0,
    );
    await tester.pumpAndSettle();

    expect(find.text(_hiberNote), findsOneWidget);
    expect(find.byType(NotificationRow), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
