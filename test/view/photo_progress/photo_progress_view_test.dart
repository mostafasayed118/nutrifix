import 'dart:io';

import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/photo_progress/comparison_view.dart';
import 'package:fitness_workout_app_1/view/photo_progress/models/progress_photo.dart';
import 'package:fitness_workout_app_1/view/photo_progress/progress_photo_store.dart';
import 'package:fitness_workout_app_1/view/photo_progress/photo_progress_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../support/temp_storage.dart';

void main() {
  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => Directory.systemTemp.path,
    );
    await initIsolatedGetStorage('photo_progress_view');
  });

  setUp(() async {
    Get.reset();
    ProgressPhotoStore.resetForTest();
    await GetStorage().erase();
  });

  testWidgets('renders the empty photo state and the add control', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Get.reset();
    ProgressPhotoStore.resetForTest();
    await tester.runAsync(ProgressPhotoStore.load);

    await tester.pumpWidget(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: PhotoProgressView(),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('No progress photos yet'), findsOneWidget);
    expect(find.text('Add photo'), findsOneWidget);
    expect(find.byIcon(Icons.photo_camera), findsOneWidget);
  });

  testWidgets('opens the add sheet and keeps compare inert with one photo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.runAsync(ProgressPhotoStore.load);
    await ProgressPhotoStore.add(
      ProgressPhoto(
        id: 1,
        path: 'assets/images/logo_1.png',
        date: DateTime(2026, 10, 1),
      ),
    );

    await tester.pumpWidget(
      const GetMaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: PhotoProgressView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.byIcon(Icons.photo_camera));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Add progress photo'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Camera'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Gallery'), findsOneWidget);

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Compare'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Compare my Photo'), findsOneWidget);
    expect(find.text('Select two photos below'), findsOneWidget);
    expect(find.text('Progress Photo'), findsOneWidget);
  });

  testWidgets('the photo progress back control pops to the host route', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.runAsync(ProgressPhotoStore.load);

    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: const Scaffold(body: Center(child: Text('HOST'))),
      ),
    );
    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(builder: (context) => const PhotoProgressView()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(
      find
          .descendant(
            of: find.byType(AppBar),
            matching: find.byType(InkWell),
          )
          .first,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(find.text('HOST'), findsOneWidget);
    expect(find.byType(PhotoProgressView), findsNothing);
  });

  testWidgets('the comparison back control pops to the host route', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.runAsync(ProgressPhotoStore.load);

    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: const Scaffold(body: Center(child: Text('HOST'))),
      ),
    );
    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(builder: (context) => const ComparisonView()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(
      find
          .descendant(
            of: find.byType(AppBar),
            matching: find.byType(InkWell),
          )
          .first,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(find.text('HOST'), findsOneWidget);
    expect(find.byType(ComparisonView), findsNothing);
  });
}
