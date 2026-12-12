import 'package:dio/dio.dart';

import 'package:nutrifix/core/content/food_models.dart';

/// The JSON fetch seam every food call goes through. Production uses
/// [dioFetchFoodJson]; tests inject a fake, so no test touches the network.
typedef FoodFetchJson = Future<Map<String, dynamic>> Function(
  Uri uri, {
  Map<String, String>? headers,
});

/// Open Food Facts API v2 base (lookup source under ODbL; see the credits
/// screen attribution). Requests carry an app-identifying User-Agent as
/// OFF etiquette requires.
const String offApiBase = 'https://world.openfoodfacts.org/api/v2';
const String offUserAgent = 'NutriFix/1.0.0 (Android; food-search)';

/// OFF budgets respected by [OffClient]: at most 10 search requests and
/// 100 product reads per minute. The client throws
/// [FoodRateLimitedException] instead of firing beyond them.
const int offMaxSearchesPerMinute = 10;
const int offMaxReadsPerMinute = 100;

/// The OFF budget for this window is spent; callers fall back to cache.
class FoodRateLimitedException implements Exception {
  const FoodRateLimitedException(this.message);

  final String message;

  @override
  String toString() => 'FoodRateLimitedException: $message';
}

/// The USDA proxy base URL is not configured, so USDA is unavailable.
/// This is a normal state (owner has not deployed the Worker yet), not an
/// error worth surfacing to the user.
class UsdaUnavailableException implements Exception {
  const UsdaUnavailableException();

  @override
  String toString() => 'UsdaUnavailableException: proxy not configured';
}

Uri offSearchUri(String query, {int pageSize = 20}) {
  return Uri.parse('$offApiBase/search').replace(
    queryParameters: <String, String>{
      'search_terms': query,
      'search_simple': '1',
      'page_size': '$pageSize',
      'fields': 'code,product_name,brands,image_url,nutriments,'
          'serving_size,serving_quantity',
    },
  );
}

Uri offBarcodeUri(String code) {
  return Uri.parse('$offApiBase/product/${Uri.encodeComponent(code)}.json')
      .replace(
    queryParameters: const <String, String>{
      'fields': 'code,product_name,brands,image_url,nutriments,'
          'serving_size,serving_quantity',
    },
  );
}

/// Minimal sliding-window limiter: at most [limit] admitted calls within
/// the trailing minute, judged by the injected clock.
class _MinuteWindow {
  _MinuteWindow(this.limit, this._now);

  final int limit;
  final DateTime Function() _now;
  final List<DateTime> _calls = <DateTime>[];

  bool admit() {
    final now = _now();
    _calls.removeWhere((t) => now.difference(t) >= const Duration(minutes: 1));
    if (_calls.length >= limit) {
      return false;
    }
    _calls.add(now);
    return true;
  }
}

/// Open Food Facts client: name search and barcode lookup over the shared
/// fetch seam, with the OFF per-minute budgets enforced client-side so the
/// app can never fire unbounded requests at the API.
class OffClient {
  OffClient({required FoodFetchJson fetchJson, DateTime Function()? now})
      : _fetchJson = fetchJson,
        _searches = _MinuteWindow(
          offMaxSearchesPerMinute,
          now ?? DateTime.now,
        ),
        _reads = _MinuteWindow(offMaxReadsPerMinute, now ?? DateTime.now);

  final FoodFetchJson _fetchJson;
  final _MinuteWindow _searches;
  final _MinuteWindow _reads;

  Map<String, String> get _headers => const <String, String>{
        'Accept': 'application/json',
        'User-Agent': offUserAgent,
      };

  Future<List<FoodProduct>> searchByName(String query) async {
    if (!_searches.admit()) {
      throw const FoodRateLimitedException(
        'Open Food Facts search budget spent for this minute.',
      );
    }
    final json = await _fetchJson(offSearchUri(query), headers: _headers);
    final products = json['products'];
    final results = <FoodProduct>[];
    if (products is List) {
      for (final entry in products) {
        if (entry is Map) {
          final product =
              FoodProduct.fromOffProduct(Map<String, dynamic>.from(entry));
          if (product != null) {
            results.add(product);
          }
        }
      }
    }
    return results;
  }

  /// One product by barcode. OFF answers HTTP 200 with body `status: 0`
  /// on a miss, so the body status decides: a miss is `null`, never an
  /// empty food.
  Future<FoodProduct?> byBarcode(String code) async {
    if (!_reads.admit()) {
      throw const FoodRateLimitedException(
        'Open Food Facts read budget spent for this minute.',
      );
    }
    final json = await _fetchJson(offBarcodeUri(code), headers: _headers);
    if (json['status'] != 1) {
      return null;
    }
    final product = json['product'];
    if (product is! Map) {
      return null;
    }
    return FoodProduct.fromOffProduct(Map<String, dynamic>.from(product));
  }
}

String _stripTrailingSlash(String base) =>
    base.endsWith('/') ? base.substring(0, base.length - 1) : base;

Uri usdaSearchUri(String baseUrl, String query, {int pageSize = 25}) {
  return Uri.parse('${_stripTrailingSlash(baseUrl)}/search').replace(
    queryParameters: <String, String>{
      'query': query,
      'pageSize': '$pageSize',
    },
  );
}

Uri usdaFoodUri(String baseUrl, String fdcId) {
  return Uri.parse('${_stripTrailingSlash(baseUrl)}/food/$fdcId');
}

/// USDA FoodData Central client that only ever talks to the owner's proxy
/// Worker ([usdaProxyBaseUrl] from `food_config.dart`). The app never
/// calls `api.nal.usda.gov` directly and never holds a key. An empty base
/// URL means USDA is unavailable and every method throws
/// [UsdaUnavailableException] without any network call.
class UsdaProxyClient {
  const UsdaProxyClient({required this.fetchJson, required this.baseUrl});

  final FoodFetchJson fetchJson;
  final String baseUrl;

  bool get isConfigured => baseUrl.trim().isNotEmpty;

  Future<List<FoodProduct>> searchByName(String query) async {
    if (!isConfigured) {
      throw const UsdaUnavailableException();
    }
    final json =
        await fetchJson(usdaSearchUri(baseUrl, query), headers: _headers);
    final foods = json['foods'];
    final results = <FoodProduct>[];
    if (foods is List) {
      for (final entry in foods) {
        if (entry is Map) {
          final product =
              FoodProduct.fromUsdaFood(Map<String, dynamic>.from(entry));
          if (product != null) {
            results.add(product);
          }
        }
      }
    }
    return results;
  }

  Future<FoodProduct?> detail(String fdcId) async {
    if (!isConfigured) {
      throw const UsdaUnavailableException();
    }
    if (!RegExp(r'^\d+$').hasMatch(fdcId)) {
      return null;
    }
    final json =
        await fetchJson(usdaFoodUri(baseUrl, fdcId), headers: _headers);
    return FoodProduct.fromUsdaFood(json);
  }

  Map<String, String> get _headers => const <String, String>{
        'Accept': 'application/json',
      };
}

/// Production [FoodFetchJson] over dio (already an app dependency). Dio
/// throws on non-2xx responses, which the repository treats as a fetch
/// failure and answers from the local cache.
Future<Map<String, dynamic>> dioFetchFoodJson(
  Uri uri, {
  Map<String, String>? headers,
}) async {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: <String, String>{
        'Accept': 'application/json',
        ...?headers,
      },
    ),
  );
  final response = await dio.getUri<dynamic>(uri);
  final data = response.data;
  if (data is Map<String, dynamic>) {
    return data;
  }
  if (data is Map) {
    return Map<String, dynamic>.from(data);
  }
  throw StateError('Food response for $uri was not a JSON object.');
}
