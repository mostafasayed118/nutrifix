import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/generate_plans.dart';
import 'package:flutter/material.dart';

import '../../core/helper/show_snack_bar.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../river_meal/new/views/home_page_meal.dart';
import '../../widget/find_eat_cell.dart';
import '../../widget/normal_button.dart';
import '../main_tab/select_view.dart';
import 'meal_food_details_view.dart';
import 'meal_schedule_store.dart';
import 'meal_schedule_view.dart';
import 'meal_type_labels.dart';
import 'models/meal_schedule_entry.dart';

class MealPlannerView extends StatefulWidget {
  const MealPlannerView({super.key});

  @override
  State<MealPlannerView> createState() => _MealPlannerViewState();
}

class _MealPlannerViewState extends State<MealPlannerView> {
  static const int _mealFoodCatalogCount = 4;

  final TextEditingController _searchController = TextEditingController();
  String _selectedMealType = 'All';
  String _searchQuery = '';

  List get findEatArr {
    final l10n = AppLocalizations.of(context);
    return [
      {
        "name": l10n.mealTypeBreakfast,
        "image": "assets/images/m_3.png",
        "number": l10n.mealPlannerFoodsCount(_mealFoodCatalogCount),
      },
      {
        "name": l10n.mealTypeLunch,
        "image": "assets/images/m_4.png",
        "number": l10n.mealPlannerFoodsCount(_mealFoodCatalogCount),
      },
    ];
  }

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadEntries() async {
    await MealScheduleStore.load();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openMealFoodDetails(Map fObj) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MealFoodDetailsView(eObj: fObj),
      ),
    );
    await _loadEntries();
  }

  List<MealScheduleEntry> get _visibleEntries {
    final entries = MealScheduleStore.byDate(DateTime.now());
    final query = _searchQuery.trim().toLowerCase();
    return entries.where((entry) {
      final matchesType =
          _selectedMealType == 'All' || entry.mealType == _selectedMealType;
      final matchesQuery =
          query.isEmpty || entry.foodName.toLowerCase().contains(query);
      return matchesType && matchesQuery;
    }).toList();
  }

  Future<void> _toggleDone(MealScheduleEntry entry) async {
    try {
      await MealScheduleStore.update(entry.copyWith(done: !entry.done));
    } catch (_) {
      if (!mounted) {
        return;
      }
      showSnackBar(
        context,
        AppLocalizations.of(context).errorMessage,
        AppColor.red,
      );
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  Future<void> _deleteEntry(MealScheduleEntry entry) async {
    try {
      await MealScheduleStore.remove(entry.id);
    } catch (_) {
      if (!mounted) {
        return;
      }
      showSnackBar(
        context,
        AppLocalizations.of(context).errorMessage,
        AppColor.red,
      );
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    // Sizes below are proportional to the readable column, not the raw panel:
    // on a tablet the shell caps the page at 720/960, so using the screen width
    // stretched the find-eat strip to ~480dp tall.
    final double cap = Responsive.of(context).contentMaxWidth;
    final double contentWidth =
        cap.isFinite && media.width > cap ? cap : media.width;
    // Even inside the capped column the strips grew with the width, which left
    // a tall card with its content pinned to the top on a tablet.
    final double findEatStripBase = (contentWidth * 0.6).clamp(200.0, 320.0);
    final double planGeneratorBase = (contentWidth * 0.37).clamp(160.0, 240.0);
    final l10n = AppLocalizations.of(context);
    final visibleEntries = _visibleEntries;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        centerTitle: true,
        elevation: 0,
        leading: Semantics(
          button: true,
          label: l10n.back,
          child: ExcludeSemantics(
            child: InkWell(
              onTap: () {
                Navigator.pop(context);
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
                  AppAssets.leftArrowIcon,
                  width: 30,
                  height: 30,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
        title: Text(
          l10n.mealPlanner,
          style: TextStyle(
            color: AppColor.black,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            fontFamily: AppStrings.fontFamilyKhand,
          ),
        ),
        actions: [
          Semantics(
            button: true,
            label: l10n.mealPlannerMoreOptions,
            child: ExcludeSemantics(
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SelectView()),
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
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.mealPlannerNutritionTitle,
                    style: TextStyle(
                      color: AppColor.black,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFamily: AppStrings.fontFamilyKhand,
                    ),
                  ),
                  SizedBox(height: media.width * 0.05),
                  Container(
                    width: double.maxFinite,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColor.primaryColor4.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      l10n.mealPlannerNoNutritionData,
                      style: TextStyle(
                        color: AppColor.gray,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        fontFamily: AppStrings.fontFamilyPoppins,
                      ),
                    ),
                  ),
                  SizedBox(height: media.width * 0.05),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 15,
                      horizontal: 15,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.primaryColor4.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            l10n.mealPlannerDailySchedule,
                            style: TextStyle(
                              color: AppColor.black,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              fontFamily: AppStrings.fontFamilyPoppins,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        NormalButton(
                          textColor: AppColor.primaryText,
                          text: l10n.check,
                          onPressed: () {
                            //Go to next page
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const MealScheduleView(),
                              ),
                            );
                          },
                          backgroundColor: AppColor.white,
                          widthSize: 68,
                          heightSize: 28,
                          borderColor: AppColor.primaryText,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: media.width * 0.05),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.mealPlannerTodayMeals,
                        style: TextStyle(
                          color: AppColor.black,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppStrings.fontFamilyPoppins,
                        ),
                      ),
                      Container(
                        height: 30,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppColor.primaryColor1,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedMealType,
                            items: <String>[
                              'All',
                              ...MealScheduleEntry.mealTypes,
                            ]
                                .map(
                                  (name) => DropdownMenuItem(
                                    value: name,
                                    child: Text(
                                      name == 'All'
                                          ? l10n.mealPlannerFilterAll
                                          : mealTypeLabel(l10n, name),
                                      style: TextStyle(
                                        color: AppColor.primaryColor4,
                                        fontSize: 14,
                                        fontFamily:
                                            AppStrings.fontFamilyPoppins,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value == null) {
                                return;
                              }
                              setState(() {
                                _selectedMealType = value;
                              });
                            },
                            icon: Icon(
                              Icons.expand_more,
                              color: AppColor.primaryText,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: media.width * 0.05),
                  Container(
                    height: 50,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: AppColor.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(color: AppColor.shadow, blurRadius: 2),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        prefixIcon: Icon(
                          Icons.search,
                          color: AppColor.gray,
                          size: 22,
                        ),
                        hintText: l10n.mealSearchMeals,
                        hintStyle: TextStyle(
                          color: AppColor.gray.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: media.width * 0.03),
                  if (visibleEntries.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          l10n.mealPlannerEmptyToday,
                          style: TextStyle(
                            color: AppColor.gray,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            fontFamily: AppStrings.fontFamilyPoppins,
                          ),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      padding: EdgeInsets.zero,
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: visibleEntries.length,
                      itemBuilder: (context, index) {
                        final entry = visibleEntries[index];
                        return _MealScheduleTile(
                          entry: entry,
                          onToggleDone: () async {
                            await _toggleDone(entry);
                          },
                          onDelete: () async {
                            await _deleteEntry(entry);
                          },
                        );
                      },
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                l10n.mealPlannerFindSomethingToEat,
                style: TextStyle(
                  color: AppColor.black,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: AppStrings.fontFamilyPoppins,
                ),
              ),
            ),
            SizedBox(
              // The cells are forced to the viewport height; at 2.0 their copy
              // needs the extra room or the column clips.
              height: findEatStripBase +
                  (MediaQuery.textScalerOf(context).scale(1.0) - 1)
                          .clamp(0.0, 1.0) *
                      72,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                scrollDirection: Axis.horizontal,
                itemCount: findEatArr.length,
                itemBuilder: (context, index) {
                  var fObj = findEatArr[index] as Map? ?? {};
                  return InkWell(
                    onTap: () {
                      _openMealFoodDetails(fObj);
                    },
                    child: FindEatCell(
                      fObj: fObj,
                      index: index,
                      onSelect: () => _openMealFoodDetails(fObj),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: media.width * 0.05),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                l10n.mealPlannerPlanGenerator,
                style: TextStyle(
                  color: AppColor.black,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: AppStrings.fontFamilyPoppins,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: SizedBox(
                height: planGeneratorBase +
                    (MediaQuery.textScalerOf(context).scale(1.0) - 1)
                            .clamp(0.0, 1.0) *
                        82,
                child: PlanGeneratorWidget(
                  titleText: l10n.mealPlannerPlanGenerator,
                  subTitleText: l10n.mealPlannerCustomizedPlans,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return const MealHomePage();
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
            SizedBox(height: media.width * 0.05),
          ],
        ),
      ),
    );
  }
}

class _MealScheduleTile extends StatelessWidget {
  const _MealScheduleTile({
    required this.entry,
    required this.onToggleDone,
    required this.onDelete,
  });

  final MealScheduleEntry entry;
  final VoidCallback onToggleDone;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: AppColor.shadow, blurRadius: 2)],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColor.primaryColor4.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.restaurant,
              color: AppColor.primaryText,
              size: 20,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.foodName,
                  style: TextStyle(
                    color: entry.done ? AppColor.gray : AppColor.black,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: AppStrings.fontFamilyPoppins,
                    decoration: entry.done ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "${mealTypeLabel(l10n, entry.mealType)} | "
                  "${entry.calories} ${l10n.mealKcalUnit}",
                  style: TextStyle(
                    color: AppColor.gray,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: entry.done
                ? l10n.mealPlannerMarkAsNotDone
                : l10n.mealPlannerMarkAsDone,
            onPressed: onToggleDone,
            icon: Icon(
              entry.done ? Icons.check_circle : Icons.check_circle_outline,
              color: entry.done ? AppColor.primaryText : AppColor.gray,
            ),
          ),
          IconButton(
            tooltip: l10n.mealPlannerDeleteMeal,
            onPressed: onDelete,
            icon: Icon(Icons.delete_outline, color: AppColor.gray),
          ),
        ],
      ),
    );
  }
}
