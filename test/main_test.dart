import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/main.dart';
import 'package:nutrifix/view/on_boarding/splash_view.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'support/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
  });

  setUp(registerAppDependencies);

  testWidgets('app boots and shows splash', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.runAsync(() => container.read(storageProvider).ensureReady());

    await tester.pumpApp(const MyApp(), container: container);
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2100));
    await tester.pump(const Duration(milliseconds: 400));
  });
}
