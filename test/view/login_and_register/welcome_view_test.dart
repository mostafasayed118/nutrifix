import 'package:nutrifix/core/settings/local_profile.dart';
import 'package:nutrifix/view/login_and_register/welcome_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../support/temp_storage.dart';
import '../../support/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initIsolatedGetStorage('welcome_view');
  });

  setUp(() async {
    Get.reset();
    await GetStorage().erase();
  });

  Future<void> pumpWelcome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(const MaterialApp(home: WelcomeView()));
    await tester.pump();
  }

  testWidgets('greets the stored profile name', (tester) async {
    await LocalProfile.save({'fullName': 'Nour'});

    await pumpWelcome(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Welcome, Nour'), findsOneWidget);
    expect(find.text('Mustafa'), findsNothing);
  });

  testWidgets('uses a generic greeting without a stored name', (tester) async {
    await pumpWelcome(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Welcome'), findsOneWidget);
    expect(find.textContaining('Mustafa'), findsNothing);
  });
}
