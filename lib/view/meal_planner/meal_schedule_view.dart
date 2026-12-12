import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/meal_planner/models/meal_schedule_entry.dart';
import 'package:nutrifix/view/meal_planner/providers/meal_schedule_provider.dart';
import 'package:nutrifix/widget/meal_food_schedule_row.dart';
import 'package:nutrifix/widget/nutritions_row.dart';
import 'package:nutrifix/widget/week_date_strip.dart';

class MealScheduleView extends ConsumerStatefulWidget {
  const MealScheduleView({super.key});

  @override
  ConsumerState<MealScheduleView> createState() => _MealScheduleViewState();
}

class _MealScheduleViewState extends ConsumerState<MealScheduleView> {
  DateTime _selectedDate = DateTime.now();

  List<_MealSection> get _sections {
    final l10n = AppLocalizations.of(context);
    return [
      _MealSection(
        title: l10n.mealScheduleBreakfastTitle,
        mealType: 'Breakfast',
        image: 'assets/images/honey_pan.png',
      ),
      _MealSection(
        title: l10n.mealTypeLunch,
        mealType: 'Lunch',
        image: 'assets/images/chicken.png',
      ),
      _MealSection(
        title: l10n.mealScheduleSnacksTitle,
        mealType: 'Snack',
        image: 'assets/images/orange.png',
      ),
      _MealSection(
        title: l10n.mealTypeDinner,
        mealType: 'Dinner',
        image: 'assets/images/salad.png',
      ),
    ];
  }

  List<MealScheduleEntry> _entries = const <MealScheduleEntry>[];

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    await ref.read(mealScheduleProvider).load();
    if (!mounted) {
      return;
    }
    setState(() {
      _entries = ref.read(mealScheduleProvider).byDate(_selectedDate);
    });
  }

  List<MealScheduleEntry> _entriesFor(_MealSection section) {
    return _entries
        .where(
          (entry) =>
              entry.mealType.toLowerCase() == section.mealType.toLowerCase(),
        )
        .toList();
  }

  NutritionRowData get _nutritionObj {
    final l10n = AppLocalizations.of(context);
    final total = _entries.fold<int>(0, (sum, entry) => sum + entry.calories);
    return NutritionRowData(
      title: l10n.calories,
      image: 'assets/images/burn.png',
      unitName: l10n.mealKcalUnit,
      value: total.toDouble(),
      maxValue: (total > 2000 ? total : 2000).toDouble(),
    );
  }

  List<Widget> _buildSection(_MealSection section) {
    final l10n = AppLocalizations.of(context);
    final entries = _entriesFor(section);
    final calories = entries.fold<int>(0, (sum, entry) => sum + entry.calories);

    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                section.title,
                style: TextStyle(
                  color: context.appColors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  fontFamily: AppConstants.fontFamilyPoppins,
                ),
              ),
            ),
            Text(
              l10n.mealScheduleItemsCalories(entries.length, calories),
              style: TextStyle(
                color: context.appColors.gray,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      if (entries.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
          child: Text(
            l10n.mealScheduleNoMeals,
            style: TextStyle(
              color: context.appColors.gray,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        )
      else
        ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            return MealFoodScheduleRow(
              meal: MealScheduleRowData(
                foodName: entry.foodName,
                timeLabel: l10n.mealScheduleEntryCalories(entry.calories),
                image: section.image,
              ),
              index: index,
            );
          },
        ),
    ];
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
        title: context.appBarTitle(l10n.mealScheduleTitle,
            fontFamily: AppConstants.fontFamilyKhand),
        actions: [
          appBarMoreButton(
            onTap: () {
              AppRoutes.navigateToSelectView(context);
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WeekDateStrip(
            weekStartsOn: DateTime.sunday,
            selectedDate: _selectedDate,
            onDateSelected: (date) => setState(() {
              _selectedDate = date;
              _entries = ref.read(mealScheduleProvider).byDate(date);
            }),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final section in _sections) ..._buildSection(section),
                  SizedBox(height: media.width * 0.05),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            l10n.mealScheduleTodayNutrition,
                            style: TextStyle(
                              color: context.appColors.black,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              fontFamily: AppConstants.fontFamilyPoppins,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: NutritionRow(nObj: _nutritionObj),
                  ),
                  SizedBox(height: media.width * 0.05),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MealSection {
  const _MealSection({
    required this.title,
    required this.mealType,
    required this.image,
  });

  final String title;
  final String mealType;
  final String image;
}
