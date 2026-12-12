import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/settings/theme_controller.dart';
import 'package:nutrifix/core/utils/app_colors.dart';

class _ThemeProbe extends StatelessWidget {
  const _ThemeProbe();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey<String>('themeProbe'),
      color: context.appColors.primaryText,
      child: Text(
        'Probe',
        style: TextStyle(color: context.appColors.primaryText),
      ),
    );
  }
}

class _ThemeHost extends ConsumerWidget {
  const _ThemeHost();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeProvider).isDark;
    return MaterialApp(
      theme: ThemeData(extensions: [AppColorTheme.light]),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        extensions: [AppColorTheme.dark],
      ),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: const Scaffold(body: _ThemeProbe()),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => ThemeController.resetForTest());
  tearDown(() => ThemeController.resetForTest());

  testWidgets(
      'switches probe colors through ThemeController without a static flag',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const _ThemeHost(),
      ),
    );
    await tester.pump();

    Color probeColor() => tester
        .widget<Container>(find.byKey(const ValueKey<String>('themeProbe')))
        .color!;

    expect(probeColor(), const Color(0xFF005055));

    await container.read(themeProvider.notifier).setDark(true);
    await tester.pumpAndSettle();

    expect(container.read(themeProvider).isDark, isTrue);
    expect(probeColor(), const Color(0xFF84D3DA));

    await container.read(themeProvider.notifier).setDark(false);
    await tester.pumpAndSettle();

    expect(container.read(themeProvider).isDark, isFalse);
    expect(probeColor(), const Color(0xFF005055));
  });
}
