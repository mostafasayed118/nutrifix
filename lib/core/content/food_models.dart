import 'dart:convert';

/// Normalized food shapes for Phase 4.
///
/// Both upstream sources (Open Food Facts and USDA FoodData Central) are
/// parsed defensively into [FoodProduct]: malformed or missing values
/// become absent (`null`) instead of throwing or being invented, and a
/// product with no usable name is dropped entirely rather than returned
/// as an empty food. Energy is normalized to kcal with the unit stated in
/// every field name; per-100g and per-serving values are kept separate,
/// with the missing basis derived only when the serving size is known.
const double kjPerKcal = 4.184;

/// Where a food came from. The wire names match the `source` column of the
/// Drift `cachedFoods` table.
enum FoodSource { off, usda }

/// Nutrition facts in one internal shape. Every value is nullable: absent
/// upstream means absent here, never zero.
class FoodNutrition {
  const FoodNutrition({
    this.energyKcalPer100g,
    this.energyKjPer100g,
    this.proteinGPer100g,
    this.carbsGPer100g,
    this.fatGPer100g,
    this.energyKcalPerServing,
    this.proteinGPerServing,
    this.carbsGPerServing,
    this.fatGPerServing,
    this.servingSizeG,
    this.servingLabel,
  });

  final double? energyKcalPer100g;
  final double? energyKjPer100g;
  final double? proteinGPer100g;
  final double? carbsGPer100g;
  final double? fatGPer100g;
  final double? energyKcalPerServing;
  final double? proteinGPerServing;
  final double? carbsGPerServing;
  final double? fatGPerServing;

  /// Serving size in grams when the source states one.
  final double? servingSizeG;

  /// The source's own serving description (e.g. OFF `serving_size`).
  final String? servingLabel;

  /// OFF `nutriments` map. Keys carry their unit and basis
  /// (`energy-kcal_100g`, `proteins_serving`, ...); aliases are accepted
  /// and numeric strings parse, everything else degrades to absent.
  factory FoodNutrition.fromOffNutriments(
    Map<String, dynamic> nutriments, {
    double? servingSizeG,
    String? servingLabel,
  }) {
    double? pick(List<String> keys) {
      for (final key in keys) {
        final value = asNullableDouble(nutriments[key]);
        if (value != null) {
          return value;
        }
      }
      return null;
    }

    return _completed(
      energyKcalPer100g: pick(const ['energy-kcal_100g', 'energy_kcal_100g']),
      energyKjPer100g: pick(const [
        'energy-kj_100g',
        'energy_kj_100g',
        'energy_100g',
      ]),
      proteinGPer100g: pick(const ['proteins_100g', 'protein_100g']),
      carbsGPer100g:
          pick(const ['carbohydrates_100g', 'carbs_100g', 'carbohydrate_100g']),
      fatGPer100g: pick(const ['fat_100g']),
      energyKcalPerServing:
          pick(const ['energy-kcal_serving', 'energy_kcal_serving']),
      proteinGPerServing: pick(const ['proteins_serving', 'protein_serving']),
      carbsGPerServing: pick(const [
        'carbohydrates_serving',
        'carbs_serving',
        'carbohydrate_serving',
      ]),
      fatGPerServing: pick(const ['fat_serving']),
      servingSizeG: servingSizeG,
      servingLabel: servingLabel,
    );
  }

  /// USDA `foodNutrients` list. Values are per 100 g; matching is by
  /// nutrient id first, then nutrient number, then nutrient name, and the
  /// energy unit (`KCAL`/`KJ`) decides the conversion. The per-serving
  /// basis is derived from the stated serving size when present.
  factory FoodNutrition.fromUsdaNutrients(
    Object? nutrients, {
    double? servingSizeG,
    String? servingLabel,
  }) {
    double? energyKcal;
    double? energyKj;
    double? protein;
    double? carbs;
    double? fat;

    if (nutrients is List) {
      for (final entry in nutrients) {
        if (entry is! Map) {
          continue;
        }
        final map = Map<String, dynamic>.from(entry);
        final value = asNullableDouble(map['value'] ?? map['amount']);
        if (value == null) {
          continue;
        }
        final unit = (map['unitName']?.toString() ?? '').toUpperCase();
        final isKj = unit.contains('KJ');
        final nutrientId = map['nutrientId']?.toString();
        final nutrientNumber = map['nutrientNumber']?.toString();
        final name = (map['nutrientName']?.toString() ?? '').toLowerCase();

        void setEnergy(double v) {
          if (isKj) {
            energyKj ??= v;
          } else {
            energyKcal ??= v;
          }
        }

        if (nutrientId == '1003' || nutrientNumber == '203') {
          protein ??= value;
        } else if (nutrientId == '1004' || nutrientNumber == '204') {
          fat ??= value;
        } else if (nutrientId == '1005' || nutrientNumber == '205') {
          carbs ??= value;
        } else if (nutrientId == '1008' ||
            nutrientId == '1062' ||
            nutrientNumber == '208' ||
            nutrientNumber == '268' ||
            name == 'energy') {
          setEnergy(value);
        } else if (name.contains('protein')) {
          protein ??= value;
        } else if (name.contains('carbohydrate')) {
          carbs ??= value;
        } else if (name.contains('fat') && !name.contains('fatty')) {
          fat ??= value;
        }
      }
    }

    return _completed(
      energyKcalPer100g: energyKcal,
      energyKjPer100g: energyKj,
      proteinGPer100g: protein,
      carbsGPer100g: carbs,
      fatGPer100g: fat,
      energyKcalPerServing: null,
      proteinGPerServing: null,
      carbsGPerServing: null,
      fatGPerServing: null,
      servingSizeG: servingSizeG,
      servingLabel: servingLabel,
    );
  }

  /// Fills the derivable gaps: kJ <-> kcal conversion, and the serving
  /// basis from per-100g (or back) when the serving size in grams is
  /// known. Nothing is derived without a stated basis.
  static FoodNutrition _completed({
    double? energyKcalPer100g,
    double? energyKjPer100g,
    double? proteinGPer100g,
    double? carbsGPer100g,
    double? fatGPer100g,
    double? energyKcalPerServing,
    double? proteinGPerServing,
    double? carbsGPerServing,
    double? fatGPerServing,
    double? servingSizeG,
    String? servingLabel,
  }) {
    var kcal100 = energyKcalPer100g;
    var kj100 = energyKjPer100g;
    if (kcal100 == null && kj100 != null) {
      kcal100 = kj100 / kjPerKcal;
    }
    if (kj100 == null && kcal100 != null) {
      kj100 = kcal100 * kjPerKcal;
    }

    var protein100 = proteinGPer100g;
    var carbs100 = carbsGPer100g;
    var fat100 = fatGPer100g;
    var kcalServing = energyKcalPerServing;
    var proteinServing = proteinGPerServing;
    var carbsServing = carbsGPerServing;
    var fatServing = fatGPerServing;

    final size = servingSizeG;
    if (size != null && size > 0) {
      double? toServing(double? per100g) =>
          per100g == null ? null : per100g * size / 100;
      double? toPer100g(double? serving) =>
          serving == null ? null : serving * 100 / size;
      kcalServing ??= toServing(kcal100);
      proteinServing ??= toServing(protein100);
      carbsServing ??= toServing(carbs100);
      fatServing ??= toServing(fat100);
      kcal100 ??= toPer100g(kcalServing);
      protein100 ??= toPer100g(proteinServing);
      carbs100 ??= toPer100g(carbsServing);
      fat100 ??= toPer100g(fatServing);
      if (kj100 == null && kcal100 != null) {
        kj100 = kcal100 * kjPerKcal;
      }
    }

    return FoodNutrition(
      energyKcalPer100g: kcal100,
      energyKjPer100g: kj100,
      proteinGPer100g: protein100,
      carbsGPer100g: carbs100,
      fatGPer100g: fat100,
      energyKcalPerServing: kcalServing,
      proteinGPerServing: proteinServing,
      carbsGPerServing: carbsServing,
      fatGPerServing: fatServing,
      servingSizeG: servingSizeG,
      servingLabel: servingLabel,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'energyKcalPer100g': energyKcalPer100g,
        'energyKjPer100g': energyKjPer100g,
        'proteinGPer100g': proteinGPer100g,
        'carbsGPer100g': carbsGPer100g,
        'fatGPer100g': fatGPer100g,
        'energyKcalPerServing': energyKcalPerServing,
        'proteinGPerServing': proteinGPerServing,
        'carbsGPerServing': carbsGPerServing,
        'fatGPerServing': fatGPerServing,
        'servingSizeG': servingSizeG,
        'servingLabel': servingLabel,
      };

  factory FoodNutrition.fromJson(Map<String, dynamic> json) {
    return FoodNutrition(
      energyKcalPer100g: asNullableDouble(json['energyKcalPer100g']),
      energyKjPer100g: asNullableDouble(json['energyKjPer100g']),
      proteinGPer100g: asNullableDouble(json['proteinGPer100g']),
      carbsGPer100g: asNullableDouble(json['carbsGPer100g']),
      fatGPer100g: asNullableDouble(json['fatGPer100g']),
      energyKcalPerServing: asNullableDouble(json['energyKcalPerServing']),
      proteinGPerServing: asNullableDouble(json['proteinGPerServing']),
      carbsGPerServing: asNullableDouble(json['carbsGPerServing']),
      fatGPerServing: asNullableDouble(json['fatGPerServing']),
      servingSizeG: asNullableDouble(json['servingSizeG']),
      servingLabel: asNullableString(json['servingLabel']),
    );
  }
}

/// One food as shown by the app, from either source. [imageUrl] is always
/// the upstream URL; third-party images are referenced, never re-hosted.
class FoodProduct {
  const FoodProduct({
    required this.source,
    required this.externalId,
    required this.name,
    this.brand,
    this.imageUrl,
    this.barcode,
    required this.nutrition,
  });

  final FoodSource source;

  /// OFF barcode (`code`) or USDA FDC id, as text. Empty when the source
  /// gave none; such search hits are shown but never cached.
  final String externalId;

  final String name;
  final String? brand;
  final String? imageUrl;
  final String? barcode;
  final FoodNutrition nutrition;

  /// One OFF product object. Returns null when there is no usable name,
  /// so a nameless entry is skipped instead of rendered as an empty food.
  static FoodProduct? fromOffProduct(Map<String, dynamic> product) {
    final name = asNullableString(product['product_name']) ??
        asNullableString(product['product_name_en']) ??
        asNullableString(product['generic_name']) ??
        asNullableString(product['brands']);
    if (name == null) {
      return null;
    }

    final code = product['code']?.toString();
    final nutrimentsRaw = product['nutriments'];
    final nutriments = nutrimentsRaw is Map
        ? Map<String, dynamic>.from(nutrimentsRaw)
        : const <String, dynamic>{};

    final servingQuantity = asNullableDouble(product['serving_quantity']);
    final servingSizeText = asNullableString(product['serving_size']);
    final servingSizeG = (servingQuantity != null && servingQuantity > 0)
        ? servingQuantity
        : parseServingSizeG(servingSizeText);

    return FoodProduct(
      source: FoodSource.off,
      externalId: code ?? '',
      name: name,
      brand: asNullableString(product['brands']),
      imageUrl: asNullableString(product['image_url']) ??
          asNullableString(product['image_small_url']),
      barcode: (code != null && code.isNotEmpty) ? code : null,
      nutrition: FoodNutrition.fromOffNutriments(
        nutriments,
        servingSizeG: servingSizeG,
        servingLabel: servingSizeText,
      ),
    );
  }

  /// One USDA search hit or detail object. Returns null without an FDC id
  /// or a description.
  static FoodProduct? fromUsdaFood(Map<String, dynamic> food) {
    final fdcId = food['fdcId']?.toString();
    final name = asNullableString(food['description']);
    if (fdcId == null || fdcId.isEmpty || name == null) {
      return null;
    }

    final servingSize = asNullableDouble(food['servingSize']);
    final servingUnit =
        (food['servingSizeUnit']?.toString() ?? '').toLowerCase();

    return FoodProduct(
      source: FoodSource.usda,
      externalId: fdcId,
      name: name,
      brand: asNullableString(food['brandOwner']) ??
          asNullableString(food['brandName']),
      imageUrl: asNullableString(food['image']),
      barcode: asNullableString(food['gtinUpc']),
      nutrition: FoodNutrition.fromUsdaNutrients(
        food['foodNutrients'],
        servingSizeG:
            (servingSize != null && servingSize > 0 && servingUnit == 'g')
                ? servingSize
                : null,
        servingLabel: asNullableString(food['householdServingFullText']),
      ),
    );
  }

  /// The normalized cache shape stored in Drift `dataJson`.
  Map<String, dynamic> toCacheJson() => <String, dynamic>{
        'source': source.name,
        'externalId': externalId,
        'name': name,
        'brand': brand,
        'imageUrl': imageUrl,
        'barcode': barcode,
        'nutrition': nutrition.toJson(),
      };

  factory FoodProduct.fromCacheJson(Map<String, dynamic> json) {
    final nutritionRaw = json['nutrition'];
    return FoodProduct(
      source: json['source']?.toString() == 'usda'
          ? FoodSource.usda
          : FoodSource.off,
      externalId: json['externalId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      brand: asNullableString(json['brand']),
      imageUrl: asNullableString(json['imageUrl']),
      barcode: asNullableString(json['barcode']),
      nutrition: nutritionRaw is Map
          ? FoodNutrition.fromJson(Map<String, dynamic>.from(nutritionRaw))
          : const FoodNutrition(),
    );
  }

  String get cacheJson => jsonEncode(toCacheJson());
}

/// A JSON number or a numeric string (comma decimal tolerated) as a
/// double; anything else is absent.
double? asNullableDouble(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  if (value is String) {
    final parsed = double.tryParse(value.trim().replaceAll(',', '.'));
    return parsed;
  }
  return null;
}

/// A trimmed non-empty string, or null when absent/blank/not a string.
String? asNullableString(Object? value) {
  if (value is! String) {
    return null;
  }
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// Grams out of an OFF `serving_size` text such as `15 g` or `1 bar (30 g)`.
double? parseServingSizeG(String? servingSize) {
  if (servingSize == null) {
    return null;
  }
  final match = RegExp(r'(\d+(?:[.,]\d+)?)\s*g\b', caseSensitive: false)
      .firstMatch(servingSize);
  if (match == null) {
    return null;
  }
  return double.tryParse(match.group(1)!.replaceAll(',', '.'));
}
