import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/meal_planner/models/food_details.dart';
import 'package:readmore/readmore.dart';

/// Horizontal macro chips of the food details sheet.
class FoodInfoNutritionSection extends StatelessWidget {
  const FoodInfoNutritionSection({
    super.key,
    required this.l10n,
    required this.nutrition,
  });

  final AppLocalizations l10n;
  final List<NutritionFact> nutrition;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Text(
            l10n.foodInfoNutrition,
            style: TextStyle(
              color: context.appColors.black,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              fontFamily: AppConstants.fontFamilyPoppins,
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
              final fact = nutrition[index];
              return Container(
                margin: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 4,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: context.appColors.primaryColor4.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.asset(
                      fact.image,
                      width: 15,
                      height: 15,
                      fit: BoxFit.contain,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        fact.value,
                        style: TextStyle(
                          color: context.appColors.black,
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
    );
  }
}

/// Collapsible description of the food details sheet.
class FoodInfoDescriptionSection extends StatelessWidget {
  const FoodInfoDescriptionSection({
    super.key,
    required this.l10n,
    required this.description,
  });

  final AppLocalizations l10n;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Text(
            l10n.foodInfoDescriptions,
            style: TextStyle(
              color: context.appColors.black,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              fontFamily: AppConstants.fontFamilyPoppins,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: ReadMoreText(
            description,
            trimLines: 4,
            colorClickableText: context.appColors.red,
            trimMode: TrimMode.Line,
            trimCollapsedText: l10n.foodInfoReadMore,
            trimExpandedText: l10n.foodInfoReadLess,
            style: TextStyle(
              color: context.appColors.gray,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            moreStyle: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: context.appColors.primaryColor4,
            ),
          ),
        ),
      ],
    );
  }
}

/// Ingredient list of the pancake recipe.
class FoodInfoIngredientsSection extends StatelessWidget {
  const FoodInfoIngredientsSection({
    super.key,
    required this.l10n,
    required this.ingredients,
  });

  final AppLocalizations l10n;
  final List<FoodIngredient> ingredients;

  @override
  Widget build(BuildContext context) {
    return ResponsivePadding(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.foodInfoIngredientsTitle,
            style: TextStyle(
              color: context.appColors.black,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              fontFamily: AppConstants.fontFamilyPoppins,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.foodInfoIngredientsCount(ingredients.length),
            style: TextStyle(
              color: context.appColors.gray,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ...List.generate(ingredients.length, (index) {
            final item = ingredients[index];
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: context.appColors.backgroundColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _ingredientIcons[index % _ingredientIcons.length],
                      size: 16,
                      color: context.appColors.primaryText,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.name,
                      style: TextStyle(
                        color: context.appColors.black,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        fontFamily: AppConstants.fontFamilyBody,
                      ),
                    ),
                  ),
                  Text(
                    item.amount,
                    style: TextStyle(
                      color: context.appColors.gray,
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
    );
  }
}

/// Numbered steps of the pancake recipe.
class FoodInfoStepsSection extends StatelessWidget {
  const FoodInfoStepsSection({
    super.key,
    required this.l10n,
    required this.steps,
  });

  final AppLocalizations l10n;
  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    return ResponsivePadding(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.foodInfoStepByStep,
            style: TextStyle(
              color: context.appColors.black,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              fontFamily: AppConstants.fontFamilyPoppins,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.foodInfoStepsCount(steps.length),
            style: TextStyle(
              color: context.appColors.gray,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ...List.generate(steps.length, (index) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: context.appColors.backgroundColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: context.appColors.primaryText,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      steps[index],
                      style: TextStyle(
                        color: context.appColors.gray,
                        fontSize: 13,
                        height: 1.4,
                        fontFamily: AppConstants.fontFamilyBody,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

const List<IconData> _ingredientIcons = <IconData>[
  Icons.grain,
  Icons.cookie,
  Icons.science,
  Icons.egg,
];
