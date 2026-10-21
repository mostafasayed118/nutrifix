import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/widget/normal_button.dart';
import 'package:flutter/material.dart';
import 'package:readmore/readmore.dart';

import '../../core/utils/app_colors.dart';
import '../../widget/food_step_detail_row.dart';
// import '../../common_widget/round_button.dart';
import '../main_tab/select_view.dart';
import 'meal_schedule_store.dart';
import 'meal_type_labels.dart';
import 'models/meal_schedule_entry.dart';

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

  List get nutritionArr {
    final l10n = AppLocalizations.of(context);
    return [
      {
        "image": "assets/images/burn.png",
        "title": l10n.foodInfoNutritionCalories
      },
      {"image": "assets/images/egg.png", "title": l10n.foodInfoNutritionFats},
      {
        "image": "assets/images/proteins.png",
        "title": l10n.foodInfoNutritionProteins
      },
      {
        "image": "assets/images/carbo.png",
        "title": l10n.foodInfoNutritionCarbs
      },
    ];
  }

  List get ingredientsArr {
    final l10n = AppLocalizations.of(context);
    return [
      {
        "image": "assets/images/flour.png",
        "title": l10n.foodInfoIngredientFlour,
        "value": l10n.foodInfoAmountGrams,
      },
      {
        "image": "assets/images/sugar.png",
        "title": l10n.foodInfoIngredientSugar,
        "value": l10n.foodInfoAmountTablespoon,
      },
      {
        "image": "assets/images/baking_soda.png",
        "title": l10n.foodInfoIngredientBakingSoda,
        "value": l10n.foodInfoAmountTeaspoon,
      },
      {
        "image": "assets/images/eggs.png",
        "title": l10n.foodInfoIngredientEggs,
        "value": l10n.foodInfoAmountItems,
      },
    ];
  }

  List get stepArr {
    final l10n = AppLocalizations.of(context);
    return [
      {"no": "1", "detail": l10n.foodInfoStepPrepare},
      {"no": "2", "detail": l10n.foodInfoStepMixDry},
      {"no": "3", "detail": l10n.foodInfoStepMixEggsMilk},
      {"no": "4", "detail": l10n.foodInfoStepCombine},
      {"no": "5", "detail": l10n.foodInfoStepPrepare},
    ];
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
    final selectedMeal = await showModalBottomSheet<String>(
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

    await MealScheduleStore.load();
    if (!mounted) {
      return;
    }
    final now = DateTime.now();
    MealScheduleStore.add(
      MealScheduleEntry(
        id: MealScheduleStore.nextId,
        date: DateTime(now.year, now.month, now.day),
        mealType: selectedMeal,
        foodName: widget.dObj["name"]?.toString() ?? '',
        calories: _caloriesValue,
      ),
    );
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.foodInfoAddedToMeal(mealTypeLabel(l10n, selectedMeal)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    final l10n = AppLocalizations.of(context);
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
                        child: Image.asset(
                          widget.dObj["b_image"].toString(),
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
                          itemCount: nutritionArr.length,
                          itemBuilder: (context, index) {
                            var nObj = nutritionArr[index] as Map? ?? {};
                            return Container(
                              margin: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 4,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColor.primaryColor4
                                    .withValues(alpha: 0.3),
                                // gradient: LinearGradient(
                                //   colors: [
                                //     TColor.primaryColor2.withValues(alpha: 0.4),
                                //     TColor.primaryColor1.withValues(alpha: 0.4)
                                //   ],
                                // ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    nObj["image"].toString(),
                                    width: 15,
                                    height: 15,
                                    fit: BoxFit.contain,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(
                                      nObj["title"].toString(),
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
                          l10n.foodInfoDescription,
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
                      const SizedBox(height: 15),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                            Text(
                              l10n.foodInfoIngredientsCount(
                                ingredientsArr.length,
                              ),
                              style: TextStyle(
                                color: AppColor.gray,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: (media.width * 0.25) + 40,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          scrollDirection: Axis.horizontal,
                          shrinkWrap: true,
                          itemCount: ingredientsArr.length,
                          itemBuilder: (context, index) {
                            var nObj = ingredientsArr[index] as Map? ?? {};
                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: media.width * 0.23,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: media.width * 0.23,
                                    height: media.width * 0.23,
                                    decoration: BoxDecoration(
                                      color: AppColor.gray
                                          .withValues(alpha: 0.050),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    alignment: Alignment.center,
                                    child: Image.asset(
                                      nObj["image"].toString(),
                                      width: 45,
                                      height: 45,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    nObj["title"].toString(),
                                    style: TextStyle(
                                      color: AppColor.black,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    nObj["value"].toString(),
                                    style: TextStyle(
                                      color: AppColor.gray,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                            Text(
                              l10n.foodInfoStepsCount(stepArr.length),
                              style: TextStyle(
                                color: AppColor.gray,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        shrinkWrap: true,
                        itemCount: stepArr.length,
                        itemBuilder: ((context, index) {
                          var sObj = stepArr[index] as Map? ?? {};

                          return FoodStepDetailRow(
                            sObj: sObj,
                            isLast: stepArr.last == sObj,
                          );
                        }),
                      ),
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
