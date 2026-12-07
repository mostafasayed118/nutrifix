import 'package:flutter/material.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/meal_planner/food_info_details_view.dart';
import 'package:nutrifix/widget/meal_category_cell.dart';
import 'package:nutrifix/widget/meal_recommend_cell.dart';
import 'package:nutrifix/widget/popular_meal_row.dart';

/// The ingredient/step strings in the ARB are one pancake recipe sample with
/// no per-food association. Only the two pancake entries carry them.
Map<String, String> _pancakeRecipeFields(AppLocalizations l10n) => {
      'ingredientName1': l10n.foodInfoIngredientFlour,
      'ingredientAmount1': l10n.foodInfoAmountGrams,
      'ingredientName2': l10n.foodInfoIngredientSugar,
      'ingredientAmount2': l10n.foodInfoAmountTablespoon,
      'ingredientName3': l10n.foodInfoIngredientBakingSoda,
      'ingredientAmount3': l10n.foodInfoAmountTeaspoon,
      'ingredientName4': l10n.foodInfoIngredientEggs,
      'ingredientAmount4': l10n.foodInfoAmountItems,
      'step1': l10n.foodInfoStepPrepare,
      'step2': l10n.foodInfoStepMixDry,
      'step3': l10n.foodInfoStepMixEggsMilk,
      'step4': l10n.foodInfoStepCombine,
    };

class MealFoodDetailsView extends StatefulWidget {
  final Map eObj;
  const MealFoodDetailsView({super.key, required this.eObj});

  @override
  State<MealFoodDetailsView> createState() => _MealFoodDetailsViewState();
}

class _MealFoodDetailsViewState extends State<MealFoodDetailsView> {
  TextEditingController txtSearch = TextEditingController();
  String _query = '';

  // Localized catalog rows, rebuilt only when the locale (or another
  // inherited dependency) changes instead of on every build/access.
  List<Map<String, String>> _categoryArr = const [];
  List<Map<String, String>> _popularArr = const [];
  List<Map<String, String>> _recommendArr = const [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final l10n = AppLocalizations.of(context);
    _categoryArr = [
      {"name": l10n.mealFoodCategorySalad, "image": "assets/images/c_1.png"},
      {"name": l10n.mealFoodCategoryCake, "image": "assets/images/c_2.png"},
      {"name": l10n.mealFoodCategoryPie, "image": "assets/images/c_3.png"},
      {
        "name": l10n.mealFoodCategorySmoothies,
        "image": "assets/images/c_4.png"
      },
    ];
    _popularArr = [
      {
        "name": l10n.mealFoodNameBlueberryPancake,
        "image": "assets/images/f_1.png",
        "b_image": "assets/images/pancake_1.png",
        "size": l10n.mealFoodSizeMedium,
        "time": l10n.mealFoodTimeMinutes(30),
        "kcal": l10n.mealFoodKcal(230),
        ..._pancakeRecipeFields(l10n),
      },
      {
        "name": l10n.mealFoodNameSalmonNigiri,
        "image": "assets/images/f_2.png",
        "b_image": "assets/images/nigiri.png",
        "size": l10n.mealFoodSizeMedium,
        "time": l10n.mealFoodTimeMinutes(20),
        "kcal": l10n.mealFoodKcal(120),
      },
    ];
    _recommendArr = [
      {
        "name": l10n.mealFoodNameHoneyPancake,
        "image": "assets/images/rd_1.png",
        "size": l10n.mealFoodSizeEasy,
        "time": l10n.mealFoodTimeMinutes(30),
        "kcal": l10n.mealFoodKcal(180),
        ..._pancakeRecipeFields(l10n),
      },
      {
        "name": l10n.mealFoodNameCanaiBread,
        "image": "assets/images/m_4.png",
        "size": l10n.mealFoodSizeEasy,
        "time": l10n.mealFoodTimeMinutes(20),
        "kcal": l10n.mealFoodKcal(230),
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    final l10n = AppLocalizations.of(context);
    final query = _query.trim().toLowerCase();
    final visiblePopular = _popularArr
        .where((item) => item["name"]!.toLowerCase().contains(query))
        .toList();
    final visibleRecommend = _recommendArr
        .where((item) => item["name"]!.toLowerCase().contains(query))
        .toList();

    return Scaffold(
      appBar: appBar(
        leading: appBarBackButton(
          onTap: () {
            Navigator.pop(context);
          },
        ),
        title: appBarTitle(widget.eObj["name"].toString(), fontSize: 22),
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
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: AppColor.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColor.shadow,
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: txtSearch,
                      onChanged: (value) {
                        setState(() {
                          _query = value;
                        });
                      },
                      decoration: InputDecoration(
                        focusedBorder: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        prefixIcon: Image.asset(
                          "assets/images/search.png",
                          width: 25,
                          height: 25,
                        ),
                        hintText: l10n.mealSearchMeals,
                        hintStyle: TextStyle(
                          color: AppColor.gray.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  ),
                ],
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
                      color: AppColor.black,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      fontFamily: AppStrings.fontFamilyPoppins,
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
                  return MealCategoryCell(cObj: cObj, index: index);
                },
              ),
            ),
            SizedBox(height: media.width * 0.05),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                l10n.mealFoodRecommendationForDiet,
                style: TextStyle(
                  color: AppColor.black,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  fontFamily: AppStrings.fontFamilyPoppins,
                ),
              ),
            ),
            SizedBox(
              height: media.width * 0.6,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                scrollDirection: Axis.horizontal,
                itemCount: visibleRecommend.length,
                itemBuilder: (context, index) {
                  var fObj = visibleRecommend[index];
                  return MealRecommendCell(
                    fObj: fObj,
                    index: index,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FoodInfoDetailsView(
                            dObj: fObj,
                            mObj: widget.eObj,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            SizedBox(height: media.width * 0.05),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                l10n.mealFoodPopular,
                style: TextStyle(
                  color: AppColor.black,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  fontFamily: AppStrings.fontFamilyBody,
                ),
              ),
            ),
            if (visiblePopular.isEmpty && visibleRecommend.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Text(
                  l10n.mealFoodNoMealsFound,
                  style: TextStyle(color: AppColor.gray, fontSize: 14),
                ),
              ),
            ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 15.0),
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: visiblePopular.length,
              itemBuilder: (context, index) {
                var fObj = visiblePopular[index];
                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            FoodInfoDetailsView(dObj: fObj, mObj: widget.eObj),
                      ),
                    );
                  },
                  child: PopularMealRow(mObj: fObj),
                );
              },
            ),
            SizedBox(height: media.width * 0.05),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    txtSearch.dispose();
    super.dispose();
  }
}
