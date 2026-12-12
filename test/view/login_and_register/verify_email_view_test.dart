import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/data/repositories/authentication_repository.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/login_and_register/verify_email_view.dart';

import '../../support/pump_app.dart';

class _FakeVerificationRepository extends AuthenticationRepository {
  _FakeVerificationRepository({this.error, this.verified = false});

  final Object? error;
  final bool verified;
  int resendCalls = 0;
  int refreshCalls = 0;

  @override
  Future<void> resendVerificationEmail() async {
    resendCalls++;
    if (error != null) {
      throw error!;
    }
  }

  @override
  Future<bool> refreshEmailVerification() async {
    refreshCalls++;
    return verified;
  }
}

Future<void> _pump(
  WidgetTester tester,
  AuthenticationRepository repository, {
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpApp(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: VerifyEmailView(repository: repository),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('renders the N11 verify email content', (tester) async {
    await _pump(tester, _FakeVerificationRepository());

    expect(tester.takeException(), isNull);
    expect(find.text('Verify your email'), findsOneWidget);
    expect(
      find.text(
        'Your email is not verified yet. Check your inbox or resend the '
        'verification email.',
      ),
      findsOneWidget,
    );
    expect(find.text('OK'), findsOneWidget);
    expect(find.text('Resend email'), findsOneWidget);
    expect(find.byIcon(Icons.mark_email_read_outlined), findsOneWidget);
  });

  testWidgets('resend sends once and shows the sent confirmation',
      (tester) async {
    final repository = _FakeVerificationRepository();
    await _pump(tester, repository);

    await tester.tap(find.text('Resend email'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(repository.resendCalls, 1);
    expect(find.text('Verification email sent.'), findsOneWidget);
    expect(find.byIcon(Icons.done_all), findsOneWidget);
  });

  testWidgets('resend failure shows the error message', (tester) async {
    final repository = _FakeVerificationRepository(
      error: StateError('offline'),
    );
    await _pump(tester, repository);

    await tester.tap(find.text('Resend email'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(repository.resendCalls, 1);
    expect(
      find.text('Could not send the verification email. Please try again.'),
      findsOneWidget,
    );
  });

  Future<void> pumpPushed(
    WidgetTester tester,
    AuthenticationRepository repository,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpApp(
      MaterialApp(
        navigatorKey: navigatorKey,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: const Scaffold(body: Center(child: Text('HOST'))),
      ),
    );
    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (context) => VerifyEmailView(repository: repository),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('checking a verified email closes the screen', (tester) async {
    final repository = _FakeVerificationRepository(verified: true);
    await pumpPushed(tester, repository);

    await tester.tap(find.text("I've verified my email"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(tester.takeException(), isNull);
    expect(repository.refreshCalls, 1);
    expect(find.byType(VerifyEmailView), findsNothing);
  });

  testWidgets('checking an unverified email stays and explains', (
    tester,
  ) async {
    final repository = _FakeVerificationRepository();
    await pumpPushed(tester, repository);

    await tester.tap(find.text("I've verified my email"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(repository.refreshCalls, 1);
    expect(find.byType(VerifyEmailView), findsOneWidget);
    expect(find.text('Please verify your email to continue'), findsOneWidget);
  });

  testWidgets('Arabic locale renders the localized title in RTL',
      (tester) async {
    await _pump(
      tester,
      _FakeVerificationRepository(),
      locale: const Locale('ar'),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('تحقّق من بريدك الإلكتروني'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(VerifyEmailView))),
      TextDirection.rtl,
    );
  });
}
