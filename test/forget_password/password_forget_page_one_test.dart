import 'package:firebase_auth/firebase_auth.dart';
import 'package:fitness_workout_app_1/app/app_routes.dart';
import 'package:fitness_workout_app_1/app/composition/app_dependencies.dart';
import 'package:fitness_workout_app_1/core/auth/local_auth.dart';
import 'package:fitness_workout_app_1/core/data/repositories/authentication_repository.dart';
import 'package:fitness_workout_app_1/forget_password/password_forget_page_one.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/login_and_register/login_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _FakeAuthRepository extends AuthenticationRepository {
  _FakeAuthRepository({this.error});

  final Object? error;
  int calls = 0;

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    calls++;
    if (error != null) {
      throw error!;
    }
  }
}

Future<void> _pumpPage(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    GetMaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const [Locale('en'), Locale('ar')],
      getPages: AppRoutes.pages,
      home: const PasswordForgetEmailPage(),
    ),
  );
  await tester.pump();
}

Future<void> _submit(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField).first, 'user@example.com');
  await tester.tap(find.text('Send'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    PasswordForgetEmailPage.repositoryFactory = null;
    Get.reset();
    registerAppDependencies();
    LocalAuth.enabled = false;
  });

  tearDown(() {
    PasswordForgetEmailPage.repositoryFactory = null;
    Get.reset();
    LocalAuth.enabled = false;
  });

  testWidgets('shows a visible error when the reset email cannot be sent',
      (tester) async {
    final repository = _FakeAuthRepository(error: Exception('offline'));
    PasswordForgetEmailPage.repositoryFactory = () => repository;
    await _pumpPage(tester);

    await _submit(tester);

    expect(repository.calls, 1);
    expect(
        find.textContaining('Could not send the reset email'), findsOneWidget);
    expect(find.byType(LoginView), findsNothing);
  });

  testWidgets('keeps an unknown account neutral and continues to login',
      (tester) async {
    final repository = _FakeAuthRepository(
      error: FirebaseAuthException(code: 'user-not-found'),
    );
    PasswordForgetEmailPage.repositoryFactory = () => repository;
    await _pumpPage(tester);

    await _submit(tester);

    expect(repository.calls, 1);
    expect(find.byType(LoginView), findsOneWidget);
  });

  testWidgets('explains that reset is unavailable in local mode',
      (tester) async {
    LocalAuth.enabled = true;
    PasswordForgetEmailPage.repositoryFactory = AuthenticationRepository.new;
    await _pumpPage(tester);

    await _submit(tester);

    expect(
      find.textContaining('Password reset is unavailable'),
      findsOneWidget,
    );
    expect(find.byType(LoginView), findsNothing);
  });

  testWidgets('rejects an invalid email before calling the repository',
      (tester) async {
    final repository = _FakeAuthRepository();
    PasswordForgetEmailPage.repositoryFactory = () => repository;
    await _pumpPage(tester);

    await tester.enterText(find.byType(TextField).first, 'not-an-email');
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(repository.calls, 0);
    expect(find.textContaining('Invalid Email'), findsOneWidget);
  });
}
