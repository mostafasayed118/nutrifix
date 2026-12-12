// Phase 4 UI contract: live food search over a fake-backed repository.
// Name search is debounced (never one network call per keystroke), the
// detail view shows brand and both nutrition bases while rendering
// absent values as absent, barcode lookup works from a typed code, and
// the credits screen carries the Open Food Facts ODbL attribution.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/content/food_client.dart';
import 'package:nutrifix/core/content/food_models.dart';
import 'package:nutrifix/core/content/food_repository.dart';
import 'package:nutrifix/core/storage/database/app_database.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/meal_planner/meal_food_details_view.dart';
import 'package:nutrifix/view/meal_planner/models/meal_catalog_item.dart';
import 'package:nutrifix/view/workout_tracker/exercise_browser/credits_screen.dart';

import '../../support/pump_app.dart';

FoodProduct _nutella() => const FoodProduct(
      source: FoodSource.off,
      externalId: '3017620422003',
      name: 'Nutella',
      brand: 'Ferrero',
      barcode: '3017620422003',
      nutrition: FoodNutrition(
        energyKcalPer100g: 546,
        energyKjPer100g: 2284.584,
        proteinGPer100g: 6.3,
        energyKcalPerServing: 81.9,
        servingSizeG: 15,
        servingLabel: '15 g',
      ),
    );

FoodProduct _bareRice() => const FoodProduct(
      source: FoodSource.off,
      externalId: '999',
      name: 'Plain Rice Cakes',
      nutrition: FoodNutrition(),
    );

class _FakeFoodRepository extends FoodRepository {
  _FakeFoodRepository(this._foods)
      : super(
          database: AppDatabase(NativeDatabase.memory()),
          offClient: OffClient(
            fetchJson: (_, {headers}) async =>
                throw StateError('no network in widget tests'),
          ),
        );

  final List<FoodProduct> _foods;
  int nameSearches = 0;
  int barcodeSearches = 0;
  String? lastBarcode;

  @override
  Future<List<FoodProduct>> cachedByName(String query) async {
    final needle = query.trim().toLowerCase();
    return _foods
        .where((food) =>
            needle.isEmpty || food.name.toLowerCase().contains(needle))
        .toList();
  }

  @override
  Future<List<FoodProduct>> searchByName(String query) async {
    nameSearches++;
    return cachedByName(query);
  }

  @override
  Future<FoodProduct?> byBarcode(String code) async {
    barcodeSearches++;
    lastBarcode = code;
    for (final food in _foods) {
      if (food.barcode == code || food.externalId == code) {
        return food;
      }
    }
    return null;
  }
}

Widget _host(Widget home) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: home,
  );
}

Future<void> _pumpSearch(
  WidgetTester tester,
  _FakeFoodRepository repository,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpApp(
    _host(
      MealFoodDetailsView(
        eObj: const MealCatalogItem(name: 'Breakfast'),
        repository: repository,
      ),
    ),
  );
  await tester.pump();
}

Future<void> _runDebouncedSearch(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('name search is debounced, not fired per keystroke', (
    tester,
  ) async {
    final repository = _FakeFoodRepository([_nutella(), _bareRice()]);
    await _pumpSearch(tester, repository);

    final nameField = find.byType(TextField).first;
    await tester.enterText(nameField, 'n');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(nameField, 'nu');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(nameField, 'nut');
    await tester.pump(const Duration(milliseconds: 399));

    expect(repository.nameSearches, 0);

    await _runDebouncedSearch(tester);

    expect(repository.nameSearches, 1);
    expect(find.text('Nutella'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('detail shows brand and both bases, absent stays absent', (
    tester,
  ) async {
    final repository = _FakeFoodRepository([_nutella()]);
    await _pumpSearch(tester, repository);

    await tester.enterText(find.byType(TextField).first, 'nutella');
    await _runDebouncedSearch(tester);
    await tester.tap(find.text('Nutella'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Ferrero'), findsOneWidget);
    expect(find.textContaining('546 kcal'), findsOneWidget);
    expect(find.textContaining('81.9 kcal'), findsOneWidget);
    expect(find.textContaining('Protein'), findsWidgets);
    expect(find.textContaining('Serving size: 15 g'), findsOneWidget);
    expect(find.textContaining('null'), findsNothing);
  });

  testWidgets('a food without nutrition renders no invented values', (
    tester,
  ) async {
    final repository = _FakeFoodRepository([_bareRice()]);
    await _pumpSearch(tester, repository);

    await tester.enterText(find.byType(TextField).first, 'rice');
    await _runDebouncedSearch(tester);
    await tester.tap(find.text('Plain Rice Cakes'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('kcal'), findsNothing);
    expect(find.textContaining('null'), findsNothing);
  });

  testWidgets('typed barcode lookup runs and shows the product', (
    tester,
  ) async {
    final repository = _FakeFoodRepository([_nutella()]);
    await _pumpSearch(tester, repository);

    await tester.enterText(find.byType(TextField).at(1), '3017620422003');
    await tester.tap(find.byTooltip('Search barcode'));
    await tester.pump();
    await tester.pump();

    expect(repository.barcodeSearches, 1);
    expect(repository.lastBarcode, '3017620422003');
    expect(find.text('Nutella'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('credits screen carries the Open Food Facts attribution', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpApp(_host(const CreditsScreen(gate: false)));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('WGER'), findsWidgets);
    expect(find.textContaining('Open Food Facts'), findsOneWidget);
    expect(find.textContaining('ODbL'), findsOneWidget);
  });
}
