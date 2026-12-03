import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps [widget] inside a fresh [ProviderScope].
///
/// Every widget test gets its own container, so providers never leak state
/// between cases the way the old global GetX container did. Tests that need
/// provider overrides can still build their own `ProviderScope` inline.
extension PumpApp on WidgetTester {
  Future<void> pumpApp(Widget widget) {
    return pumpWidget(ProviderScope(child: widget));
  }
}
