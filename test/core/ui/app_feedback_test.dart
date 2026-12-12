import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/ui/app_feedback.dart';

import '../../support/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('snackbar shows on a host mounted on the root navigator key', (
    tester,
  ) async {
    await tester.pumpApp(keyedApp(home: const Scaffold(body: SizedBox())));
    await tester.pump();

    showAppSnackBar('Saved', 'Plan saved');
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Plan saved'), findsOneWidget);

    // Drain the auto-dismiss timer so the test ends with none pending.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('dialog completes when dismissed by a barrier tap', (
    tester,
  ) async {
    await tester.pumpApp(keyedApp(home: const Scaffold(body: SizedBox())));
    await tester.pump();

    var completed = false;
    unawaited(
      showAppDialog(const AlertDialog(content: Text('Continue?'))).then(
        (_) => completed = true,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Continue?'), findsOneWidget);
    expect(completed, isFalse);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(completed, isTrue);
  });

  testWidgets('feedback is a documented no-op without the root key', (
    tester,
  ) async {
    await tester.pumpApp(
      const MaterialApp(home: Scaffold(body: SizedBox())),
    );
    await tester.pump();

    showAppSnackBar('Saved', 'Plan saved');
    await showAppDialog(const AlertDialog(content: Text('Continue?')));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
  });
}
