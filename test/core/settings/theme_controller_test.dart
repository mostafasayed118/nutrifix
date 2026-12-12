import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/settings/theme_controller.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    AppStorage.resetForTests();
    ThemeController.resetForTest();
  });

  tearDown(() {
    ThemeController.resetForTest();
  });

  test('setDark flips the reactive flag', () async {
    final container = ProviderContainer.test();

    expect(container.read(themeProvider).isDark, isFalse);

    await container.read(themeProvider.notifier).setDark(true);

    expect(container.read(themeProvider).isDark, isTrue);

    await container.read(themeProvider.notifier).setDark(false);

    expect(container.read(themeProvider).isDark, isFalse);
  });

  test('the persisted value round-trips through the in-memory fallback',
      () async {
    final first = ProviderContainer.test();
    await first.read(themeProvider.notifier).init();
    await first.read(themeProvider.notifier).setDark(true);

    final second = ProviderContainer.test();
    await second.read(themeProvider.notifier).init();

    expect(second.read(themeProvider).isDark, isTrue);
  });

  test('a fresh controller starts in light mode', () async {
    final container = ProviderContainer.test();
    await container.read(themeProvider.notifier).init();

    expect(container.read(themeProvider).isDark, isFalse);
  });
}
