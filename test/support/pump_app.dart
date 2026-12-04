import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

/// Pumps [widget] inside a provider container.
///
/// Every widget test gets a fresh container, so providers never leak state
/// between cases the way the old global GetX container did. Pass [container]
/// when the test needs to seed or inspect providers before the first frame;
/// pass [overrides] for a one-off fake.
extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget widget, {
    ProviderContainer? container,
    List<Override> overrides = const <Override>[],
  }) {
    final resolved = container ?? ProviderContainer(overrides: overrides);
    if (container == null) {
      addTearDown(resolved.dispose);
    }
    return pumpWidget(
      UncontrolledProviderScope(container: resolved, child: widget),
    );
  }
}
