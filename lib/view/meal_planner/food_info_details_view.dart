import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/ui/app_feedback.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/meal_planner/meal_type_labels.dart';
import 'package:nutrifix/view/meal_planner/models/food_details.dart';
import 'package:nutrifix/view/meal_planner/models/meal_catalog_item.dart';
import 'package:nutrifix/view/meal_planner/models/meal_schedule_entry.dart';
import 'package:nutrifix/view/meal_planner/providers/meal_schedule_provider.dart';
import 'package:nutrifix/view/meal_planner/widgets/food_info_add_to_meal_bar.dart';
import 'package:nutrifix/view/meal_planner/widgets/food_info_header.dart';
import 'package:nutrifix/view/meal_planner/widgets/food_info_sections.dart';

class FoodInfoDetailsView extends ConsumerStatefulWidget {
  final MealCatalogItem mObj;
  final MealCatalogItem dObj;
  const FoodInfoDetailsView({
    super.key,
    required this.dObj,
    required this.mObj,
  });

  @override
  ConsumerState<FoodInfoDetailsView> createState() =>
      _FoodInfoDetailsViewState();
}

class _FoodInfoDetailsViewState extends ConsumerState<FoodInfoDetailsView> {
  bool _isFavorite = false;

  /// `nextId` is read outside the store, so a second submit while the first is
  /// in flight would read the same id.
  bool _saving = false;

  late FoodDetails _details;

  @override
  void initState() {
    super.initState();
    _details = FoodDetails.fromCatalog(
      meal: widget.mObj,
      food: widget.dObj,
    );
  }

  @override
  void didUpdateWidget(covariant FoodInfoDetailsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dObj != widget.dObj || oldWidget.mObj != widget.mObj) {
      _details = FoodDetails.fromCatalog(
        meal: widget.mObj,
        food: widget.dObj,
      );
    }
  }

  Future<void> _addToSchedule() async {
    if (_saving) {
      return;
    }
    final selectedMeal = await showModalBottomSheet<String>(
      // Keep the sheet readable on tablets instead of stretching it full width.
      constraints: const BoxConstraints(maxWidth: 640),
      context: context,
      backgroundColor: context.appColors.white,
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
                    color: context.appColors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    fontFamily: AppConstants.fontFamilyPoppins,
                  ),
                ),
              ),
              ...MealScheduleEntry.mealTypes.map(
                (mealType) => ListTile(
                  leading: Icon(
                    Icons.restaurant,
                    color: context.appColors.primaryText,
                  ),
                  title: Text(
                    mealTypeLabel(sheetL10n, mealType),
                    style: TextStyle(
                      color: context.appColors.black,
                      fontWeight: FontWeight.w500,
                      fontFamily: AppConstants.fontFamilyPoppins,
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
      final repository = ref.read(mealScheduleProvider);
      await repository.load();
      if (!mounted) {
        return;
      }
      final now = DateTime.now();
      // Whatever detail the catalog food actually carries is kept; fields the
      // catalog does not provide stay null instead of being invented.
      final details = _details;
      await repository.add(
        MealScheduleEntry(
          id: repository.nextId,
          date: DateTime(now.year, now.month, now.day),
          mealType: selectedMeal,
          foodName: details.scheduleFoodName,
          calories: details.calories,
          imagePath: details.scheduleImagePath,
          proteinGrams: details.proteinGrams,
          carbsGrams: details.carbsGrams,
          fatsGrams: details.fatsGrams,
          description: details.scheduleDescription,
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
    final media = MediaQuery.of(context).size;
    final l10n = AppLocalizations.of(context);
    final details = _details;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: context.appColors.primaryG1),
      ),
      child: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            const FoodInfoTopBar(),
            FoodInfoHero(width: media.width, imagePath: details.imagePath),
          ];
        },
        body: Container(
          decoration: BoxDecoration(
            color: context.appColors.white,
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
                              color:
                                  context.appColors.gray.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: media.width * 0.05),
                      FoodInfoTitleRow(
                        l10n: l10n,
                        title: details.title,
                        facts: details.facts,
                        isFavorite: _isFavorite,
                        onFavoriteToggle: () =>
                            setState(() => _isFavorite = !_isFavorite),
                        byline: details.brand,
                      ),
                      if (details.nutritionLines.isNotEmpty) ...[
                        SizedBox(height: media.width * 0.03),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final line in details.nutritionLines)
                                Text(
                                  line,
                                  style: TextStyle(
                                    color: context.appColors.gray,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                      if (details.nutrition.isNotEmpty) ...[
                        SizedBox(height: media.width * 0.05),
                        FoodInfoNutritionSection(
                          l10n: l10n,
                          nutrition: details.nutrition,
                        ),
                      ],
                      if (details.description != null) ...[
                        SizedBox(height: media.width * 0.05),
                        FoodInfoDescriptionSection(
                          l10n: l10n,
                          description: details.description!,
                        ),
                      ],
                      if (details.ingredients.isNotEmpty) ...[
                        SizedBox(height: media.width * 0.05),
                        FoodInfoIngredientsSection(
                          l10n: l10n,
                          ingredients: details.ingredients,
                        ),
                      ],
                      if (details.steps.isNotEmpty) ...[
                        SizedBox(height: media.width * 0.05),
                        FoodInfoStepsSection(
                          l10n: l10n,
                          steps: details.steps,
                        ),
                      ],
                      SizedBox(height: media.width * 0.25),
                    ],
                  ),
                ),
                FoodInfoAddToMealBar(
                  l10n: l10n,
                  mealName: details.mealName,
                  onPressed: _addToSchedule,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
