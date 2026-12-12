// Phase 4 contract: defensive OFF/USDA parsing, offline-first Drift
// cache, OFF rate budgets, and graceful USDA-disabled behavior.
// A fake fetch function stands in for HTTP (no real network in tests).
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/core/content/food_client.dart';
import 'package:nutrifix/core/content/food_models.dart';
import 'package:nutrifix/core/content/food_repository.dart';
import 'package:nutrifix/core/storage/database/app_database.dart';

import '../../support/sqlite_test_setup.dart';

Map<String, dynamic> _offProduct({String code = '3017620422003'}) =>
    <String, dynamic>{
      'code': code,
      'product_name': 'Nutella',
      'brands': 'Ferrero',
      'image_url': 'https://images.example/nutella.jpg',
      'serving_size': '15 g',
      'serving_quantity': 15,
      'nutriments': <String, dynamic>{
        'energy-kcal_100g': 546,
        'proteins_100g': 6.3,
        'carbohydrates_100g': 61,
        'fat_100g': 31,
        'energy-kcal_serving': 81.9,
        'proteins_serving': 0.945,
      },
    };

class _FakeFetch {
  Object? error;
  Map<String, dynamic> Function(Uri uri)? handler;
  final List<Uri> calls = <Uri>[];

  Future<Map<String, dynamic>> call(Uri uri,
      {Map<String, String>? headers}) async {
    calls.add(uri);
    final failure = error;
    if (failure != null) {
      throw failure;
    }
    final handle = handler;
    if (handle != null) {
      return handle(uri);
    }
    if (uri.path.contains('/product/')) {
      return <String, dynamic>{'status': 1, 'product': _offProduct()};
    }
    return <String, dynamic>{
      'count': 1,
      'products': <Map<String, dynamic>>[_offProduct()],
    };
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  ensureTestSqlite();

  late AppDatabase database;
  late _FakeFetch fetch;
  late OffClient offClient;
  late FoodRepository repository;
  var now = DateTime(2026, 12, 11, 12);

  FoodRepository buildRepo({UsdaProxyClient? usda}) {
    return FoodRepository(
      database: database,
      offClient: offClient,
      usdaClient: usda,
      now: () => now,
    );
  }

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    fetch = _FakeFetch();
    offClient = OffClient(fetchJson: fetch.call, now: () => now);
    repository = buildRepo();
    now = DateTime(2026, 12, 11, 12);
  });

  tearDown(() async {
    await database.close();
  });

  group('OFF parsing traps', () {
    test('barcode miss is judged by body status, never an empty food',
        () async {
      fetch.handler = (uri) => <String, dynamic>{
            'status': 0,
            'status_verbose': 'product not found',
          };

      final result = await repository.byBarcode('0000000000000');

      expect(result, isNull);
      expect(fetch.calls.single.path, contains('/product/0000000000000'));
    });

    test('kJ-only energy is normalized to kcal per 100 g', () {
      final product = FoodProduct.fromOffProduct(<String, dynamic>{
        'code': '1',
        'product_name': 'Kj Only',
        'nutriments': <String, dynamic>{'energy-kj_100g': 418.4},
      });

      expect(product, isNotNull);
      expect(product!.nutrition.energyKcalPer100g, closeTo(100, 0.001));
      expect(product.nutrition.energyKjPer100g, closeTo(418.4, 0.001));
    });

    test('per-serving values stay per-serving and per-100g is derived', () {
      final product = FoodProduct.fromOffProduct(_offProduct())!;

      expect(product.nutrition.energyKcalPer100g, closeTo(546, 0.001));
      expect(product.nutrition.energyKcalPerServing, closeTo(81.9, 0.001));
      expect(product.nutrition.proteinGPerServing, closeTo(0.945, 0.001));
      // carbs/fat have no serving value upstream: derived from 15 g serving.
      expect(product.nutrition.carbsGPerServing, closeTo(9.15, 0.001));
      expect(product.nutrition.fatGPer100g, closeTo(31, 0.001));
      expect(product.nutrition.servingSizeG, 15);
    });

    test('malformed nutrition degrades to absent values, never crashes', () {
      final product = FoodProduct.fromOffProduct(<String, dynamic>{
        'code': '2',
        'product_name': 'Broken Macros',
        'image_url': 42,
        'nutriments': <String, dynamic>{
          'energy-kcal_100g': 'not-a-number',
          'proteins_100g': <String>['x'],
          'carbohydrates_100g': null,
          'fat_100g': true,
        },
      });

      expect(product, isNotNull);
      expect(product!.name, 'Broken Macros');
      expect(product.nutrition.energyKcalPer100g, isNull);
      expect(product.nutrition.proteinGPer100g, isNull);
      expect(product.nutrition.carbsGPer100g, isNull);
      expect(product.nutrition.fatGPer100g, isNull);
      expect(product.imageUrl, isNull);
    });

    test('a product with no name at all is skipped, not returned empty', () {
      final product = FoodProduct.fromOffProduct(
          <String, dynamic>{'nutriments': <String, dynamic>{}});

      expect(product, isNull);
    });
  });

  group('repository and cache', () {
    test('search parses OFF, caches in Drift, then reads offline', () async {
      final results = await repository.searchByName('nutella');

      expect(results.map((f) => f.name), contains('Nutella'));
      expect(results.single.brand, 'Ferrero');
      expect(fetch.calls.single.host, 'world.openfoodfacts.org');
      expect(fetch.calls.single.queryParameters['search_terms'], 'nutella');

      fetch.error = Exception('offline');
      final cached = await repository.cachedByName('nutella');
      expect(cached.map((f) => f.name), contains('Nutella'));

      // A repeat search within the TTL is served from cache (no fetch), so
      // the OFF search budget is not spent twice for the same query.
      final callsBefore = fetch.calls.length;
      final again = await repository.searchByName('nutella');
      expect(again.map((f) => f.name), contains('Nutella'));
      expect(fetch.calls.length, callsBefore);
    });

    test('barcode lookup caches the product and serves it offline', () async {
      final product = await repository.byBarcode('3017620422003');
      expect(product?.name, 'Nutella');

      fetch.error = Exception('offline');
      final offline = await repository.byBarcode('3017620422003');
      expect(offline?.name, 'Nutella');
      expect(offline?.nutrition.energyKcalPer100g, closeTo(546, 0.001));
    });

    test('corrupted cache rows are skipped, valid ones survive', () async {
      await repository.searchByName('nutella');
      await database.into(database.cachedFoods).insert(
            CachedFoodsCompanion.insert(
              source: 'off',
              externalId: const Value('broken'),
              name: 'Broken',
              dataJson: 'not-json{{',
              fetchedAt: DateTime(2026, 12, 11),
            ),
          );

      final cached = await repository.cachedByName('');

      expect(cached.map((f) => f.name), contains('Nutella'));
      expect(cached.map((f) => f.externalId), isNot(contains('broken')));
    });

    test('OFF search budget stops the 11th search in a minute', () async {
      for (var i = 0; i < 10; i++) {
        await repository.searchByName('query$i');
      }
      final callsAfterTen = fetch.calls.length;

      final eleventh = await repository.searchByName('query10');

      expect(fetch.calls.length, callsAfterTen);
      // Budget exhausted: served from whatever is cached, or empty.
      expect(eleventh, isA<List<FoodProduct>>());

      // After the window slides past, searches flow again.
      now = now.add(const Duration(seconds: 61));
      await repository.searchByName('query11');
      expect(fetch.calls.length, callsAfterTen + 1);
    });

    test('OFF requests identify the app with a User-Agent header', () async {
      String? seenAgent;
      fetch.handler = (uri) {
        return <String, dynamic>{
          'count': 0,
          'products': <Map<String, dynamic>>[],
        };
      };

      // The fake fetch records through the client seam: wrap it to capture
      // the headers the client passes.
      final capturing = OffClient(
        fetchJson: (uri, {headers}) async {
          seenAgent = headers?['User-Agent'];
          return fetch.call(uri, headers: headers);
        },
        now: () => now,
      );
      final repo = FoodRepository(database: database, offClient: capturing);

      await repo.searchByName('anything');

      expect(seenAgent, isNotNull);
      expect(seenAgent, contains('NutriFix'));
    });
  });

  group('USDA through the proxy', () {
    test('unconfigured proxy means USDA is unavailable and OFF carries on',
        () async {
      final usda = UsdaProxyClient(fetchJson: fetch.call, baseUrl: '');

      expect(usda.isConfigured, isFalse);
      await expectLater(
          usda.searchByName('rice'), throwsA(isA<UsdaUnavailableException>()));

      final repoWithUsda = buildRepo(usda: usda);
      final results = await repoWithUsda.searchByName('nutella');
      expect(results.map((f) => f.name), contains('Nutella'));
    });

    test('configured proxy parses USDA search and detail nutrients', () async {
      final usdaFetch = _FakeFetch();
      usdaFetch.handler = (uri) {
        if (uri.path == '/food/12345') {
          return <String, dynamic>{
            'fdcId': 12345,
            'description': 'Rice, white, cooked',
            'brandOwner': 'Example Brand',
            'servingSize': 186,
            'servingSizeUnit': 'g',
            'foodNutrients': <Map<String, dynamic>>[
              <String, dynamic>{
                'nutrientId': 1008,
                'nutrientName': 'Energy',
                'unitName': 'KCAL',
                'value': 130,
              },
              <String, dynamic>{
                'nutrientId': 1003,
                'nutrientName': 'Protein',
                'unitName': 'G',
                'value': 2.7,
              },
              <String, dynamic>{
                'nutrientId': 1004,
                'nutrientName': 'Total lipid (fat)',
                'unitName': 'G',
                'value': 0.3,
              },
              <String, dynamic>{
                'nutrientId': 1005,
                'nutrientName': 'Carbohydrate, by difference',
                'unitName': 'G',
                'value': 28,
              },
            ],
          };
        }
        return <String, dynamic>{
          'foods': <Map<String, dynamic>>[
            <String, dynamic>{
              'fdcId': 12345,
              'description': 'Rice, white, cooked',
              'dataType': 'SR Legacy',
              'foodNutrients': <Map<String, dynamic>>[
                <String, dynamic>{
                  'nutrientId': 1008,
                  'nutrientName': 'Energy',
                  'unitName': 'KCAL',
                  'value': 130,
                },
              ],
            },
          ],
        };
      };
      final usda = UsdaProxyClient(
        fetchJson: usdaFetch.call,
        baseUrl: 'https://proxy.example/',
      );
      final repo = buildRepo(usda: usda);

      final detail = await repo.usdaDetail('12345');

      expect(detail, isNotNull);
      expect(detail!.name, 'Rice, white, cooked');
      expect(detail.brand, 'Example Brand');
      expect(detail.nutrition.energyKcalPer100g, closeTo(130, 0.001));
      expect(detail.nutrition.proteinGPer100g, closeTo(2.7, 0.001));
      expect(detail.nutrition.energyKcalPerServing, closeTo(241.8, 0.001));
      // Every USDA call went to the proxy host, never to USDA directly.
      expect(usdaFetch.calls, isNotEmpty);
      expect(usdaFetch.calls.every((u) => u.host == 'proxy.example'), isTrue);
      expect(usdaFetch.calls.first.path, '/food/12345');
    });
  });
}
