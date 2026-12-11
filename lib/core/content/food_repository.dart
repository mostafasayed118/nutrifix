import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:nutrifix/core/content/food_client.dart';
import 'package:nutrifix/core/content/food_models.dart';
import 'package:nutrifix/core/storage/database/app_database.dart';
import 'package:nutrifix/core/utils/app_logger.dart';

/// Offline-first food access (Phase 4, Part B), following the Phase 3
/// WGER pattern.
///
/// Successful fetches are written to the Drift `cachedFoods` table before
/// being returned, so viewed foods stay readable offline and search
/// results are cached to save the OFF rate-limit budget. Media is only
/// ever referenced by the API URL, never re-hosted.
///
/// Cache keys and expiry:
/// - Food rows: the composite key (`source`, `externalId`) where source
///   is `off` (barcode) or `usda` (FDC id). A fresh row (younger than
///   [foodCacheTtl]) is served without a network round trip; a stale row
///   is still the offline fallback when the network fails.
/// - Search queries: a `metaEntries` row keyed `food_search:<normalized
///   query>` holding the result references and fetch time. A fresh entry
///   (younger than [searchCacheTtl]) answers repeat searches with no
///   fetch at all.
class FoodRepository {
  FoodRepository({
    required AppDatabase database,
    required OffClient offClient,
    UsdaProxyClient? usdaClient,
    DateTime Function()? now,
    this.searchCacheTtl = const Duration(days: 1),
    this.foodCacheTtl = const Duration(days: 30),
  })  : _database = database,
        _offClient = offClient,
        _usdaClient = usdaClient,
        _now = now ?? DateTime.now;

  final AppDatabase _database;
  final OffClient _offClient;
  final UsdaProxyClient? _usdaClient;
  final DateTime Function() _now;

  final Duration searchCacheTtl;
  final Duration foodCacheTtl;

  /// True when a USDA proxy base URL is configured and the source may be
  /// used. Until the owner deploys the Worker this stays false and the
  /// repository continues over Open Food Facts only.
  bool get isUsdaConfigured => _usdaClient?.isConfigured ?? false;

  static String _normalizeQuery(String query) =>
      query.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  /// Name search: fresh search-cache entry first (no network), then OFF,
  /// then USDA when configured and OFF yielded nothing, then the cached
  /// foods matching the name. Never throws for network or budget reasons.
  Future<List<FoodProduct>> searchByName(String query) async {
    final normalized = _normalizeQuery(query);
    if (normalized.isEmpty) {
      return const <FoodProduct>[];
    }

    final cachedSearch = await _readSearchCache(normalized);
    if (cachedSearch != null) {
      return cachedSearch;
    }

    List<FoodProduct> offResults = const <FoodProduct>[];
    var offFailed = false;
    try {
      offResults = await _offClient.searchByName(query.trim());
    } catch (error) {
      offFailed = true;
      AppLogger.error('FoodRepository.searchByName.off', error);
    }
    if (offResults.isNotEmpty) {
      await _cacheAll(offResults);
      await _writeSearchCache(normalized, offResults);
      return offResults;
    }

    if (isUsdaConfigured) {
      final usdaResults = await _searchUsda(query.trim());
      if (usdaResults != null && usdaResults.isNotEmpty) {
        return usdaResults;
      }
    }

    if (!offFailed) {
      // OFF answered with no hits: a definitive empty answer, but only
      // when USDA had no say either.
      if (isUsdaConfigured) {
        return _byNameCache(normalized);
      }
      return offResults;
    }
    return _byNameCache(normalized);
  }

  Future<List<FoodProduct>?> _searchUsda(String query) async {
    final client = _usdaClient;
    if (client == null || !client.isConfigured) {
      return null;
    }
    try {
      final results = await client.searchByName(query);
      await _cacheAll(results);
      await _writeSearchCache(_normalizeQuery(query), results);
      return results;
    } catch (error) {
      AppLogger.error('FoodRepository.searchByName.usda', error);
      return null;
    }
  }

  /// One food by typed/pasted barcode (OFF). A fresh cache row answers
  /// without network; a body-status miss is a definitive `null`; a
  /// network failure falls back to whatever is cached.
  Future<FoodProduct?> byBarcode(String code) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    final cached = await cachedFood(FoodSource.off, trimmed);
    if (cached != null && await _isFresh(cached)) {
      return cached;
    }
    try {
      final product = await _offClient.byBarcode(trimmed);
      if (product != null) {
        await _upsert(product);
      }
      return product;
    } catch (error) {
      AppLogger.error('FoodRepository.byBarcode', error);
      return cached;
    }
  }

  /// One USDA food by FDC id through the proxy, under the same
  /// fresh-cache / fetch / stale-fallback rule as [byBarcode].
  Future<FoodProduct?> usdaDetail(String fdcId) async {
    final cached = await cachedFood(FoodSource.usda, fdcId);
    if (cached != null && await _isFresh(cached)) {
      return cached;
    }
    final client = _usdaClient;
    if (client == null || !client.isConfigured) {
      return cached;
    }
    try {
      final product = await client.detail(fdcId);
      if (product != null) {
        await _upsert(product);
      }
      return product;
    } catch (error) {
      AppLogger.error('FoodRepository.usdaDetail', error);
      return cached;
    }
  }

  /// Everything cached so far, name-filtered when [query] is given.
  /// Corrupted cache rows are logged and skipped (P34 policy).
  Future<List<FoodProduct>> cachedByName(String query) async {
    return _byNameCache(_normalizeQuery(query));
  }

  /// The cached food for one (`source`, `externalId`) key, or null.
  Future<FoodProduct?> cachedFood(FoodSource source, String externalId) async {
    final row = await (_database.select(_database.cachedFoods)
          ..where(
            (t) =>
                t.source.equals(source.name) & t.externalId.equals(externalId),
          ))
        .getSingleOrNull();
    if (row == null) {
      return null;
    }
    return _parseRow(row);
  }

  Future<List<FoodProduct>> _byNameCache(String normalized) async {
    final rows = await _database.select(_database.cachedFoods).get();
    final foods = <FoodProduct>[];
    for (final row in rows) {
      // Search-cache rows keep the real source; only parse real foods.
      if (row.source != FoodSource.off.name &&
          row.source != FoodSource.usda.name) {
        continue;
      }
      final food = _parseRow(row);
      if (food == null) {
        continue;
      }
      if (normalized.isEmpty || food.name.toLowerCase().contains(normalized)) {
        foods.add(food);
      }
    }
    foods.sort((a, b) => a.name.compareTo(b.name));
    return foods;
  }

  FoodProduct? _parseRow(CachedFood row) {
    try {
      final decoded = jsonDecode(row.dataJson);
      if (decoded is Map) {
        return FoodProduct.fromCacheJson(Map<String, dynamic>.from(decoded));
      }
      throw const FormatException('cached payload is not a JSON object');
    } catch (error) {
      AppLogger.error(
        'FoodRepository.cache',
        'Discarding corrupted cached food ${row.externalId}: $error',
      );
      return null;
    }
  }

  Future<bool> _isFresh(FoodProduct product) async {
    final row = await (_database.select(_database.cachedFoods)
          ..where(
            (t) =>
                t.source.equals(product.source.name) &
                t.externalId.equals(product.externalId),
          ))
        .getSingleOrNull();
    if (row == null) {
      return false;
    }
    return _now().difference(row.fetchedAt) < foodCacheTtl;
  }

  Future<void> _upsert(FoodProduct food) async {
    if (food.externalId.isEmpty) {
      return;
    }
    // No unique constraint on (source, externalId) in v1 schema, so the
    // upsert is an explicit delete-then-insert inside one statement
    // sequence; the row count for a key stays at one.
    await (_database.delete(_database.cachedFoods)
          ..where(
            (t) =>
                t.source.equals(food.source.name) &
                t.externalId.equals(food.externalId),
          ))
        .go();
    await _database.into(_database.cachedFoods).insert(
          CachedFoodsCompanion.insert(
            source: food.source.name,
            externalId: Value(food.externalId),
            name: food.name,
            dataJson: food.cacheJson,
            fetchedAt: _now(),
          ),
        );
  }

  Future<void> _cacheAll(List<FoodProduct> foods) async {
    for (final food in foods) {
      await _upsert(food);
    }
  }

  Future<List<FoodProduct>?> _readSearchCache(String normalized) async {
    final key = _searchCacheKey(normalized);
    final row = await (_database.select(_database.metaEntries)
          ..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    if (row == null) {
      return null;
    }
    try {
      final decoded = jsonDecode(row.value);
      if (decoded is! Map) {
        return null;
      }
      final map = Map<String, dynamic>.from(decoded);
      final fetchedAt = DateTime.tryParse(map['fetchedAt']?.toString() ?? '');
      if (fetchedAt == null || _now().difference(fetchedAt) >= searchCacheTtl) {
        return null;
      }
      final refs = map['refs'];
      if (refs is! List) {
        return null;
      }
      final foods = <FoodProduct>[];
      for (final ref in refs) {
        if (ref is Map) {
          final refMap = Map<String, dynamic>.from(ref);
          final source = refMap['s']?.toString() == 'usda'
              ? FoodSource.usda
              : FoodSource.off;
          final food = await cachedFood(source, refMap['e']?.toString() ?? '');
          if (food != null) {
            foods.add(food);
          }
        }
      }
      return foods.isEmpty ? null : foods;
    } catch (error) {
      AppLogger.error('FoodRepository.searchCache', error);
      return null;
    }
  }

  Future<void> _writeSearchCache(
    String normalized,
    List<FoodProduct> foods,
  ) async {
    final refs = <Map<String, String>>[
      for (final food in foods)
        if (food.externalId.isNotEmpty)
          <String, String>{'s': food.source.name, 'e': food.externalId},
    ];
    if (refs.isEmpty) {
      return;
    }
    await _database.into(_database.metaEntries).insert(
          MetaEntriesCompanion.insert(
            key: _searchCacheKey(normalized),
            value: jsonEncode(<String, dynamic>{
              'fetchedAt': _now().toIso8601String(),
              'refs': refs,
            }),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  static String _searchCacheKey(String normalized) => 'food_search:$normalized';
}
