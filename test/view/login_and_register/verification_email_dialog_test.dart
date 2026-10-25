import 'package:fitness_workout_app_1/core/data/repositories/authentication_repository.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/login_and_register/verification_email_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeVerificationRepository extends AuthenticationRepository {
  _FakeVerificationRepository({this.error});

  final Object? error;
  int resendCalls = 0;

  @override
  Future<void> resendVerificationEmail() async {
    resendCalls++;
    if (error != null) {
      throw error!;
    }
  }
}

class _DialogResult {
  bool? value;
  bool completed = false;
}

Future<_DialogResult> _openDialog(
  WidgetTester tester,
  AuthenticationRepository repository,
) async {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final result = _DialogResult();
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () async {
                result.value = await showDialog<bool>(
                  context: context,
                  builder: (_) =>
                      VerificationEmailDialog(repository: repository),
                );
                result.completed = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return result;
}

void main() {
  testWidgets('resend reports success and closes the dialog', (tester) async {
    final repository = _FakeVerificationRepository();
    final result = await _openDialog(tester, repository);

    expect(find.text('Verify your email'), findsOneWidget);
    expect(find.textContaining('not verified yet'), findsOneWidget);

    await tester.tap(find.text('Resend email'));
    await tester.pumpAndSettle();

    expect(repository.resendCalls, 1);
    expect(result.completed, isTrue);
    expect(result.value, isTrue);
    expect(find.byType(VerificationEmailDialog), findsNothing);
  });

  testWidgets('resend reports failure and closes the dialog', (tester) async {
    final repository = _FakeVerificationRepository(error: Exception('offline'));
    final result = await _openDialog(tester, repository);

    await tester.tap(find.text('Resend email'));
    await tester.pumpAndSettle();

    expect(repository.resendCalls, 1);
    expect(result.completed, isTrue);
    expect(result.value, isFalse);
    expect(find.byType(VerificationEmailDialog), findsNothing);
  });

  testWidgets('dismissing the dialog does not resend', (tester) async {
    final repository = _FakeVerificationRepository();
    final result = await _openDialog(tester, repository);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(repository.resendCalls, 0);
    expect(result.completed, isTrue);
    expect(result.value, isNull);
    expect(find.byType(VerificationEmailDialog), findsNothing);
  });
}
