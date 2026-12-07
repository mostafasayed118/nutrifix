import 'package:flutter/material.dart';
import 'package:nutrifix/core/ui/app_feedback.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/main_tab/select_view.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_store.dart';
import 'package:nutrifix/view/meal_planner/meal_type_labels.dart';
import 'package:nutrifix/view/meal_planner/models/meal_schedule_entry.dart';
import 'package:nutrifix/widget/normal_button.dart';
import 'package:readmore/readmore.dart';

class FoodInfoDetailsView extends StatefulWidget {
  final Map mObj;
  final Map dObj;
  const FoodInfoDetailsView({
    super.key,
    required this.dObj,
    required this.mObj,
  });

  @override
  State<FoodInfoDetailsView> createState() => _FoodInfoDetailsViewState();
}

class _FoodInfoDetailsViewState extends State<FoodInfoDetailsView> {
  bool _isFavorite = false;

  /// `nextId` is read outside the store, so a second submit while the first is
  /// in flight would read the same id.
  bool _saving = false;

  String? _field(String key) {
    final value = widget.dObj[key]?.toString().trim();
    if (value == null || value.isEmpty || value == 'null') {
      return null;
    }
    return value;
  }

  List<Map<String, String>> get nutritionArr {
    final entries = <Map<String, String>>[];
    void add(String key, String image) {
      final value = _field(key);
      if (value != null) {
        entries.add({"image": image, "value": value});
      }
    }

    add('kcal', 'assets/images/burn.png');
    add('fats', 'assets/images/egg.png');
    add('proteins', 'assets/images/proteins.png');
    add('carbs', 'assets/images/carbo.png');
    return entries;
  }

  /// The recipe fields are optional food-map entries: only the two pancake
  /// foods carry them, so the sections can never appear on another food.
  List<_Ingredient> get ingredients {
    final result = <_Ingredient>[];
    for (var i = 1; i <= 4; i++) {
      final name = _field('ingredientName$i');
      final amount = _field('ingredientAmount$i');
      if (name != null && amount != null) {
        result.add(_Ingredient(name, amount));
      }
    }
    return result;
  }

  List<String> get steps {
    final result = <String>[];
    for (var i = 1; i <= 4; i++) {
      final step = _field('step$i');
      if (step != null) {
        result.add(step);
      }
    }
    return result;
  }

  int get _caloriesValue {
    final raw = widget.dObj["kcal"]?.toString() ?? '';
    final match = RegExp(r'\d+').firstMatch(raw);
    if (match == null) {
      return 0;
    }
    return int.tryParse(match.group(0)!) ?? 0;
  }

  Future<void> _addToSchedule() async {
    if (_saving) {
      return;
    }
    final selectedMeal = await showModalBottomSheet<String>(
      // Keep the sheet readable on tablets instead of stretching it full width.
      constraints: const BoxConstraints(maxWidth: 640),
      context: context,
      backgroundColor: AppColor.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        final sheetL10n = AppLocalizations.of(sheetContext);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Text(
                  sheetL10n.foodInfoAddToWhichMeal,
                  style: TextStyle(
                    color: AppColor.black,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    fontFamily: AppStrings.fontFamilyPoppins,
                  ),
                ),
              ),
              ...MealScheduleEntry.mealTypes.map(
                (mealType) => ListTile(
                  leading: Icon(
                    Icons.restaurant,
                    color: AppColor.primaryText,
                  ),
                  title: Text(
                    mealTypeLabel(sheetL10n, mealType),
                    style: TextStyle(
                      color: AppColor.black,
                      fontWeight: FontWeight.w500,
                      fontFamily: AppStrings.fontFamilyPoppins,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext, mealType);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );

    if (selectedMeal == null) {
      return;
    }

    _saving = true;
    try {
      await MealScheduleStore.load();
      if (!mounted) {
        return;
      }
      final now = DateTime.now();
      // Capture whatever detail the catalog food actually carries; fields
      // the catalog does not provide stay null instead of being invented.
      int? macro(String key) {
        final raw = widget.dObj[key];
        if (raw is num) {
          return raw.toInt();
        }
        return int.tryParse(
            RegExp(r'\d+').firstMatch(raw?.toString() ?? '')?.group(0) ?? '');
      }

      final imagePath = widget.dObj["b_image"]?.toString() ??
          widget.dObj["image"]?.toString();
      await MealScheduleStore.add(
        MealScheduleEntry(
          id: MealScheduleStore.nextId,
          date: DateTime(now.year, now.month, now.day),
          mealType: selectedMeal,
          foodName: widget.dObj["name"]?.toString() ?? '',
          calories: _caloriesValue,
          imagePath: (imagePath != null && imagePath.trim().isNotEmpty)
              ? imagePath.trim()
              : null,
          proteinGrams: macro('proteins'),
          carbsGrams: macro('carbs'),
          fatsGrams: macro('fats'),
          description: widget.dObj["description"]?.toString(),
        ),
      );
      if (!mounted) {
        return;
      }
      final l10n = AppLocalizations.of(context);
      showAppMessage(
        l10n.foodInfoAddedToMeal(mealTypeLabel(l10n, selectedMeal)),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      showAppMessage(
        AppLocalizations.of(context).errorMessage,
        success: false,
      );
    } finally {
      _saving = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    final l10n = AppLocalizations.of(context);
    final foodImage = _field('b_image') ?? _field('image');
    final description = _field('description');
    final facts = [_field('size'), _field('time')].whereType<String>().join(
          ' · ',
        );
    final nutrition = nutritionArr;
    final ingredientRows = ingredients;
    final stepRows = steps;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: AppColor.primaryG1),
      ),
      child: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              backgroundColor: Colors.transparent,
              centerTitle: true,
              elevation: 0,
              leading: InkWell(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  margin: const EdgeInsets.all(8),
                  height: 40,
                  width: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Image.asset(
                    AppAssets.leftArrowIcon,
                    width: 30,
                    height: 30,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              actions: [
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SelectView(),
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    height: 40,
                    width: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      // color: TColor.lightGray,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Image.asset(
                      AppAssets.twoDotsIcon,
                      width: 30,
                      height: 30,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ],
            ),
            SliverAppBar(
              backgroundColor: Colors.transparent,
              centerTitle: true,
              elevation: 0,
              leadingWidth: 0,
              leading: Container(),
              expandedHeight: media.width * 0.55,
              flexibleSpace: ClipRect(
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Transform.scale(
                      scale: 1.25,
                      child: Container(
                        width: media.width * 0.55,
                        height: media.width * 0.51,
                        decoration: BoxDecoration(
                          color: AppColor.onPrimary.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(
                            media.width * 0.275,
                          ),
                        ),
                      ),
                    ),
                    Transform.scale(
                      scale: 1.25,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: foodImage == null
                            ? const SizedBox.shrink()
                            : Image.asset(
                                foodImage,
                                width: media.width * 0.50,
                                height: media.width * 0.51,
                                fit: BoxFit.contain,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ];
        },
        body: Container(
          decoration: BoxDecoration(
            color: AppColor.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(25),
              topRight: Radius.circular(25),
            ),
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 50,
                            height: 4,
                            decoration: BoxDecoration(
                              color: AppColor.gray.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: media.width * 0.05),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.dObj["name"].toString(),
                                    style: TextStyle(
                                      color: AppColor.black,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: AppStrings.fontFamilyPoppins,
                                    ),
                                  ),
                                  Text(
                                    l10n.foodInfoByNutriFix,
                                    style: TextStyle(
                                      color: AppColor.gray,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  if (facts.isNotEmpty)
                                    Text(
                                      facts,
                                      style: TextStyle(
                                        color: AppColor.gray,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: l10n.foodInfoFavorite,
                              onPressed: () =>
                                  setState(() => _isFavorite = !_isFavorite),
                              icon: Icon(
                                _isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color:
                                    _isFavorite ? AppColor.red : AppColor.gray,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (nutrition.isNotEmpty) ...[
                        SizedBox(height: media.width * 0.05),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          child: Text(
                            l10n.foodInfoNutrition,
                            style: TextStyle(
                              color: AppColor.black,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              fontFamily: AppStrings.fontFamilyPoppins,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 50,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            scrollDirection: Axis.horizontal,
                            shrinkWrap: true,
                            itemCount: nutrition.length,
                            itemBuilder: (context, index) {
                              final nObj = nutrition[index];
                              return Container(
                                margin: const EdgeInsets.symmetric(
                                  vertical: 8,
                                  horizontal: 4,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColor.primaryColor4.withValues(
                                    alpha: 0.3,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Image.asset(
                                      nObj["image"]!,
                                      width: 15,
                                      height: 15,
                                      fit: BoxFit.contain,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        nObj["value"]!,
                                        style: TextStyle(
                                          color: AppColor.black,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                      if (description != null) ...[
                        SizedBox(height: media.width * 0.05),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          child: Text(
                            l10n.foodInfoDescriptions,
                            style: TextStyle(
                              color: AppColor.black,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              fontFamily: AppStrings.fontFamilyPoppins,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          child: ReadMoreText(
                            description,
                            trimLines: 4,
                            colorClickableText: AppColor.red,
                            trimMode: TrimMode.Line,
                            trimCollapsedText: l10n.foodInfoReadMore,
                            trimExpandedText: l10n.foodInfoReadLess,
                            style: TextStyle(
                              color: AppColor.gray,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            moreStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColor.primaryColor4,
                            ),
                          ),
                        ),
                      ],
                      if (ingredientRows.isNotEmpty) ...[
                        SizedBox(height: media.width * 0.05),
                        ResponsivePadding(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.foodInfoIngredientsTitle,
                                style: TextStyle(
                                  color: AppColor.black,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: AppStrings.fontFamilyPoppins,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.foodInfoIngredientsCount(
                                  ingredientRows.length,
                                ),
                                style: TextStyle(
                                  color: AppColor.gray,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ...List.generate(ingredientRows.length, (index) {
                                final item = ingredientRows[index];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          color: AppColor.backgroundColor,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Icon(
                                          _ingredientIcons[
                                              index % _ingredientIcons.length],
                                          size: 16,
                                          color: AppColor.primaryText,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          item.name,
                                          style: TextStyle(
                                            color: AppColor.black,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            fontFamily:
                                                AppStrings.fontFamilyBody,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        item.amount,
                                        style: TextStyle(
                                          color: AppColor.gray,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ],
                      if (stepRows.isNotEmpty) ...[
                        SizedBox(height: media.width * 0.05),
                        ResponsivePadding(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.foodInfoStepByStep,
                                style: TextStyle(
                                  color: AppColor.black,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: AppStrings.fontFamilyPoppins,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.foodInfoStepsCount(stepRows.length),
                                style: TextStyle(
                                  color: AppColor.gray,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ...List.generate(stepRows.length, (index) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          color: AppColor.backgroundColor,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Center(
                                          child: Text(
                                            '${index + 1}',
                                            style: TextStyle(
                                              color: AppColor.primaryText,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          stepRows[index],
                                          style: TextStyle(
                                            color: AppColor.gray,
                                            fontSize: 13,
                                            height: 1.4,
                                            fontFamily:
                                                AppStrings.fontFamilyBody,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ],
                      SizedBox(height: media.width * 0.25),
                    ],
                  ),
                ),
                SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 20,
                        ),
                        child: NormalButton(
                          textColor: AppColor.primaryText,
                          text: l10n.foodInfoAddToMeal(
                            widget.mObj["name"].toString(),
                          ),
                          onPressed: _addToSchedule,
                          backgroundColor: AppColor.white,
                          widthSize: 315,
                          heightSize: 60,
                          borderColor: AppColor.primaryText,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Ingredient {
  const _Ingredient(this.name, this.amount);

  final String name;
  final String amount;
}

const List<IconData> _ingredientIcons = <IconData>[
  Icons.grain,
  Icons.cookie,
  Icons.science,
  Icons.egg,
];
