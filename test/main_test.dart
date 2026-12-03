import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/core/cache/cache_helper.dart';
import 'package:nutrifix/main.dart';
import 'package:nutrifix/view/on_boarding/splash_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'support/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    Get.put(CacheHelper());
    await Get.find<CacheHelper>().init();
  });

  setUp(registerAppDependencies);

  testWidgets('app boots and shows splash', (tester) async {
    await tester.pumpApp(const MyApp());
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(GetMaterialApp), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2100));
    await tester.pump(const Duration(milliseconds: 400));
  });
}
