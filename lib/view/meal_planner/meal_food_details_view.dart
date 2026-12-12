import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/content/food_models.dart';
import 'package:nutrifix/core/content/food_repository.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/meal_planner/food_info_details_view.dart';
import 'package:nutrifix/view/meal_planner/models/meal_catalog_item.dart';
import 'package:nutrifix/widget/meal_category_cell.dart';

/// Live food search for one meal slot (Phase 4).
///
/// Name search is debounced (400 ms, no per-keystroke network calls):
/// cached Drift results are shown immediately, then the repository
/// answer (OFF, and USDA through the proxy when configured) replaces
/// them. Barcode lookup accepts a typed or pasted code only; camera
/// scanning is a recorded follow-up. The former static popular/recommend
/// food lists are gone: every row here comes from the food repository.
/// The four category chips remain as a named offline seed: they carry no
/// food data, only labels that seed a live search.
class MealFoodDetailsView extends ConsumerStatefulWidget {
  final MealCatalogItem eObj;

  /// Test seam: tests pass a fake-backed repository; production reads
  /// [foodRepositoryProvider].
  final FoodRepository? repository;

  const MealFoodDetailsView({super.key, required this.eObj, this.repository});

  @override
  ConsumerState<MealFoodDetailsView> createState() =>
      _MealFoodDetailsViewState();
}

class _MealFoodDetailsViewState extends ConsumerState<MealFoodDetailsView> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _barcodeController = TextEditingController();
  Timer? _debounce;

  List<FoodProduct> _results = const <FoodProduct>[];
  bool _loading = false;
  bool _searched = false;
  int _requestSeq = 0;

  // Localized category seeds, rebuilt only when the locale (or another
  // inherited dependency) changes instead of on every build/access.
  List<MealCatalogItem> _categoryArr = const [];

  FoodRepository get _repository =>
      widget.repository ?? ref.read(foodRepositoryProvider);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final l10n = AppLocalizations.of(context);
    _categoryArr = [
      MealCatalogItem(
          name: l10n.mealFoodCategorySalad, image: 'assets/images/c_1.png'),
      MealCatalogItem(
          name: l10n.mealFoodCategoryCake, image: 'assets/images/c_2.png'),
      MealCatalogItem(
          name: l10n.mealFoodCategoryPie, image: 'assets/images/c_3.png'),
      MealCatalogItem(
          name: l10n.mealFoodCategorySmoothies, image: 'assets/images/c_4.png'),
    ];
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      unawaited(_searchByName(value));
    });
  }

  Future<void> _searchByName(String rawQuery) async {
    final query = rawQuery.trim();
    final seq = ++_requestSeq;
    if (query.isEmpty) {
      if (!mounted) {
        return;
      }
      setState(() {
        _results = const <FoodProduct>[];
        _searched = false;
        _loading = false;
      });
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _searched = true;
      _loading = true;
    });

    // Cached results first so the list answers immediately, then the
    // repository result (which itself may serve the fresh search cache
    // without spending OFF budget).
    try {
      final cached = await _repository.cachedByName(query);
      if (mounted && seq == _requestSeq && cached.isNotEmpty) {
        setState(() {
          _results = cached;
        });
      }
    } catch (_) {
      // Cache misses are not errors worth surfacing; the live search
      // below still runs.
    }

    try {
      final fresh = await _repository.searchByName(query);
      if (!mounted || seq != _requestSeq) {
        return;
      }
      setState(() {
        _results = fresh;
      });
    } catch (_) {
      if (!mounted || seq != _requestSeq) {
        return;
      }
      setState(() {
        _results = const <FoodProduct>[];
      });
    } finally {
      if (mounted && seq == _requestSeq) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  Future<void> _searchBarcode() async {
    final code = _barcodeController.text.trim();
    if (code.isEmpty) {
      return;
    }
    final seq = ++_requestSeq;
    _debounce?.cancel();
    if (!mounted) {
      return;
    }
    setState(() {
      _searched = true;
      _loading = true;
    });
    try {
      final product = await _repository.byBarcode(code);
      if (!mounted || seq != _requestSeq) {
        return;
      }
      setState(() {
        _results =
            product == null ? const <FoodProduct>[] : <FoodProduct>[product];
      });
    } catch (_) {
      if (!mounted || seq != _requestSeq) {
        return;
      }
      setState(() {
        _results = const <FoodProduct>[];
      });
    } finally {
      if (mounted && seq == _requestSeq) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  void _openFood(FoodProduct food) {
    unawaited(
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (context) => FoodInfoDetailsView(
            dObj: _catalogFromFood(food, AppLocalizations.of(context)),
            mObj: widget.eObj,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: context.appBar(
        leading: appBarBackButton(
          onTap: () {
            Navigator.pop(context);
          },
        ),
        title: context.appBarTitle(widget.eObj.name, fontSize: 22),
        actions: [
          appBarMoreButton(
            onTap: () {
              AppRoutes.navigateToSelectView(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _searchField(
              context,
              l10n,
              controller: _searchController,
              hint: l10n.mealSearchMeals,
              onChanged: _onSearchChanged,
            ),
            SizedBox(height: media.width * 0.03),
            _searchField(
              context,
              l10n,
              controller: _barcodeController,
              hint: l10n.foodBarcodeHint,
              onChanged: (_) {},
              onSubmitted: (_) => unawaited(_searchBarcode()),
              trailing: IconButton(
                tooltip: l10n.foodBarcodeSearch,
                icon: const Icon(Icons.qr_code),
                onPressed: () => unawaited(_searchBarcode()),
              ),
            ),
            SizedBox(height: media.width * 0.05),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.mealFoodCategory,
                    style: TextStyle(
                      color: context.appColors.black,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      fontFamily: AppConstants.fontFamilyPoppins,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 120,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                scrollDirection: Axis.horizontal,
                itemCount: _categoryArr.length,
                itemBuilder: (context, index) {
                  var cObj = _categoryArr[index];
                  return GestureDetector(
                    onTap: () {
                      _searchController.text = cObj.name;
                      _debounce?.cancel();
                      unawaited(_searchByName(cObj.name));
                    },
                    child: MealCategoryCell(cObj: cObj, index: index),
                  );
                },
              ),
            ),
            SizedBox(height: media.width * 0.05),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                l10n.foodSearchResults,
                style: TextStyle(
                  color: context.appColors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  fontFamily: AppConstants.fontFamilyBody,
                ),
              ),
            ),
            if (_loading && _results.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_searched && _results.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Text(
                  l10n.mealFoodNoMealsFound,
                  style: TextStyle(color: context.appColors.gray, fontSize: 14),
                ),
              ),
            ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 15.0),
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: _results.length,
              itemBuilder: (context, index) {
                final food = _results[index];
                return InkWell(
                  onTap: () => _openFood(food),
                  child: _resultRow(context, l10n, food),
                );
              },
            ),
            SizedBox(height: media.width * 0.05),
          ],
        ),
      ),
    );
  }

  Widget _searchField(
    BuildContext context,
    AppLocalizations l10n, {
    required TextEditingController controller,
    required String hint,
    required ValueChanged<String> onChanged,
    ValueChanged<String>? onSubmitted,
    Widget? trailing,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: context.appColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: context.appColors.shadow,
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              decoration: InputDecoration(
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
                prefixIcon: Image.asset(
                  "assets/images/search.png",
                  width: 25,
                  height: 25,
                ),
                hintText: hint,
                hintStyle: TextStyle(
                  color: context.appColors.gray.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget _resultRow(
    BuildContext context,
    AppLocalizations l10n,
    FoodProduct food,
  ) {
    final energy = _energySummary(food, l10n);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.appColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: context.appColors.shadow, blurRadius: 2)],
      ),
      child: Row(
        children: [
          _thumbnail(food),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.name,
                  style: TextStyle(
                    color: context.appColors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: AppConstants.fontFamilyPoppins,
                  ),
                ),
                if (food.brand != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    food.brand!,
                    style: TextStyle(
                      color: context.appColors.black,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                if (energy != null) ...[
                  const SizedBox(height: 5),
                  Text(
                    energy,
                    style: TextStyle(
                      color: context.appColors.gray,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _thumbnail(FoodProduct food) {
    final url = food.imageUrl;
    if (url == null || url.isEmpty) {
      return const SizedBox(
        width: 50,
        height: 50,
        child: Icon(Icons.restaurant, size: 32),
      );
    }
    return Image.network(
      url,
      width: 50,
      height: 50,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => const SizedBox(
        width: 50,
        height: 50,
        child: Icon(Icons.restaurant, size: 32),
      ),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }
}

/// The list-row energy label: per-100g kcal when present, else per-serving.
/// Missing energy renders no line at all, never a zero.
String? _energySummary(FoodProduct food, AppLocalizations l10n) {
  final per100g = food.nutrition.energyKcalPer100g;
  if (per100g != null) {
    return l10n.foodKcalLine(
      _formatNumber(per100g),
      l10n.foodBasisPer100g,
    );
  }
  final perServing = food.nutrition.energyKcalPerServing;
  if (perServing != null) {
    return l10n.foodKcalLine(
      _formatNumber(perServing),
      l10n.foodBasisPerServing,
    );
  }
  return null;
}

/// Converts one live food into the catalog shape the details screen and
/// the add-to-meal flow already consume. The `kcal` label prefers the
/// per-serving value (so the scheduled calories are per serving when the
/// source states one); every provided basis is spelled out in
/// `nutritionLines`. Absent values stay absent.
MealCatalogItem _catalogFromFood(FoodProduct food, AppLocalizations l10n) {
  final nutrition = food.nutrition;
  final lines = <String>[];

  void addKcal(double? value, String basis) {
    if (value != null) {
      lines.add(l10n.foodKcalLine(_formatNumber(value), basis));
    }
  }

  void addGrams(String label, double? per100g, double? perServing) {
    if (per100g != null && perServing != null) {
      lines.add(
        l10n.foodGramsLine(
            label, _formatNumber(per100g), l10n.foodBasisPer100g),
      );
      lines.add(
        l10n.foodGramsLine(
            label, _formatNumber(perServing), l10n.foodBasisPerServing),
      );
    } else if (per100g != null) {
      lines.add(
        l10n.foodGramsLine(
            label, _formatNumber(per100g), l10n.foodBasisPer100g),
      );
    } else if (perServing != null) {
      lines.add(
        l10n.foodGramsLine(
            label, _formatNumber(perServing), l10n.foodBasisPerServing),
      );
    }
  }

  addKcal(nutrition.energyKcalPer100g, l10n.foodBasisPer100g);
  addKcal(nutrition.energyKcalPerServing, l10n.foodBasisPerServing);
  addGrams(
    l10n.foodMacroProtein,
    nutrition.proteinGPer100g,
    nutrition.proteinGPerServing,
  );
  addGrams(
    l10n.foodMacroCarbs,
    nutrition.carbsGPer100g,
    nutrition.carbsGPerServing,
  );
  addGrams(
    l10n.foodMacroFat,
    nutrition.fatGPer100g,
    nutrition.fatGPerServing,
  );
  if (nutrition.servingLabel != null) {
    lines.add(l10n.foodServingLine(nutrition.servingLabel!));
  } else if (nutrition.servingSizeG != null) {
    lines.add(
        l10n.foodServingLine('${_formatNumber(nutrition.servingSizeG!)} g'));
  }

  final kcalValue =
      nutrition.energyKcalPerServing ?? nutrition.energyKcalPer100g;
  String gramsLabel(double? value) =>
      value == null ? '' : '${_formatNumber(value)}g';

  return MealCatalogItem(
    name: food.name,
    image: food.imageUrl ?? '',
    bigImage: food.imageUrl ?? '',
    kcal: kcalValue == null ? '' : l10n.mealFoodKcal(kcalValue.round()),
    proteins:
        gramsLabel(nutrition.proteinGPerServing ?? nutrition.proteinGPer100g),
    carbs: gramsLabel(nutrition.carbsGPerServing ?? nutrition.carbsGPer100g),
    fats: gramsLabel(nutrition.fatGPerServing ?? nutrition.fatGPer100g),
    brand: food.brand ?? '',
    nutritionLines: lines,
  );
}

String _formatNumber(double value) {
  if (value == value.roundToDouble()) {
    return '${value.toInt()}';
  }
  return value.toStringAsFixed(1);
}
