import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/river_calories/new/widgets/nutrition_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import '../../../support/pump_app.dart';

Widget _host(Widget child) {
  return GetMaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  testWidgets('NutritionCardNew renders the four macro values', (tester) async {
    await tester.pumpApp(
      _host(
        const NutritionCardNew(
          title: 'Oatmeal',
          description: '',
          sugar: '5 g',
          protein: '10 g',
          fibers: '4 g',
          fats: '6 g',
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Oatmeal'), findsOneWidget);
    expect(find.text('Sugar: 5 g'), findsOneWidget);
    expect(find.text('Protein: 10 g'), findsOneWidget);
    expect(find.text('Fibers: 4 g'), findsOneWidget);
    expect(find.text('Fats: 6 g'), findsOneWidget);
  });

  testWidgets('NutritionCardNew shows an honest empty state', (tester) async {
    await tester.pumpApp(
      _host(const NutritionCardNew(title: 'Unknown', description: '')),
    );
    await tester.pump();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(NutritionCardNew)),
    );
    expect(find.text(l10n.aiCaloriesNoValues), findsOneWidget);
  });
}
