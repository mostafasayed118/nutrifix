import 'package:fitness_workout_app_1/geminl_calories/new/widgets/error_dialog.dart';
import 'package:fitness_workout_app_1/geminl_calories/new/widgets/loader.dart';
import 'package:fitness_workout_app_1/geminl_calories/new/widgets/nutrition_card.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Widget _host(Widget child) {
  return GetMaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('ErrorDialogNew shows the localized title and the message',
      (tester) async {
    await tester.pumpWidget(_host(const ErrorDialogNew(message: 'Boom')));
    await tester.pump();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(ErrorDialogNew)),
    );
    expect(find.text(l10n.commonError), findsOneWidget);
    expect(find.text('Boom'), findsOneWidget);
    expect(find.text(l10n.ok), findsOneWidget);
  });

  testWidgets('LoaderNew draws a progress indicator', (tester) async {
    await tester.pumpWidget(_host(const LoaderNew()));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('NutritionCardNew renders the title and description',
      (tester) async {
    await tester.pumpWidget(
      _host(
        const SingleChildScrollView(
          child: NutritionCardNew(
            title: 'Oatmeal',
            description: '290 kcal',
            sugar: '5 g',
            protein: '10 g',
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Oatmeal'), findsOneWidget);
    expect(find.text('290 kcal'), findsOneWidget);
  });
}
