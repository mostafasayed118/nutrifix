import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/meal_planner/meal_type_labels.dart';
import 'package:nutrifix/view/meal_planner/models/meal_schedule_entry.dart';
import 'package:nutrifix/widget/normal_button.dart';

/// Today's nutrition summary header and its honest empty card.
class MealPlannerNutritionCard extends StatelessWidget {
  const MealPlannerNutritionCard({
    super.key,
    required this.l10n,
    required this.mediaWidth,
  });

  final AppLocalizations l10n;
  final double mediaWidth;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.mealPlannerNutritionTitle,
          style: TextStyle(
            color: context.appColors.black,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: AppConstants.fontFamilyKhand,
          ),
        ),
        SizedBox(height: mediaWidth * 0.05),
        Container(
          width: double.maxFinite,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: context.appColors.primaryColor4.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            l10n.mealPlannerNoNutritionData,
            style: TextStyle(
              color: context.appColors.gray,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              fontFamily: AppConstants.fontFamilyPoppins,
            ),
          ),
        ),
      ],
    );
  }
}

/// Daily schedule shortcut to the meal schedule screen.
class MealPlannerScheduleCard extends StatelessWidget {
  const MealPlannerScheduleCard({
    super.key,
    required this.l10n,
    required this.onOpenSchedule,
  });

  final AppLocalizations l10n;
  final VoidCallback onOpenSchedule;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
      decoration: BoxDecoration(
        color: context.appColors.primaryColor4.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              l10n.mealPlannerDailySchedule,
              style: TextStyle(
                color: context.appColors.black,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                fontFamily: AppConstants.fontFamilyPoppins,
              ),
            ),
          ),
          const SizedBox(width: 8),
          NormalButton(
            textColor: context.appColors.primaryText,
            text: l10n.check,
            onPressed: onOpenSchedule,
            backgroundColor: context.appColors.white,
            widthSize: 68,
            heightSize: 28,
            borderColor: context.appColors.primaryText,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ],
      ),
    );
  }
}

/// Meal-type filter, search box and today's scheduled meals.
class MealPlannerTodayMealsSection extends StatelessWidget {
  const MealPlannerTodayMealsSection({
    super.key,
    required this.l10n,
    required this.mediaWidth,
    required this.selectedMealType,
    required this.onMealTypeChanged,
    required this.searchController,
    required this.onSearchChanged,
    required this.entries,
    required this.onToggleDone,
    required this.onEdit,
    required this.onDelete,
  });

  final AppLocalizations l10n;
  final double mediaWidth;
  final String selectedMealType;
  final ValueChanged<String> onMealTypeChanged;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final List<MealScheduleEntry> entries;
  final Future<void> Function(MealScheduleEntry entry) onToggleDone;
  final Future<void> Function(MealScheduleEntry entry) onEdit;
  final Future<void> Function(MealScheduleEntry entry) onDelete;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.mealPlannerTodayMeals,
              style: TextStyle(
                color: context.appColors.black,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: AppConstants.fontFamilyPoppins,
              ),
            ),
            Container(
              height: 51,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                border: Border.all(
                  color: context.appColors.primaryColor1,
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedMealType,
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
                              color: context.appColors.primaryColor4,
                              fontSize: 14,
                              fontFamily: AppConstants.fontFamilyPoppins,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) {
                      return;
                    }
                    onMealTypeChanged(value);
                  },
                  icon: Icon(
                    Icons.expand_more,
                    color: context.appColors.primaryText,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: mediaWidth * 0.05),
        Container(
          height: 50,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: context.appColors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(color: context.appColors.shadow, blurRadius: 2),
            ],
          ),
          child: TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            decoration: InputDecoration(
              border: InputBorder.none,
              prefixIcon: Icon(
                Icons.search,
                color: context.appColors.gray,
                size: 22,
              ),
              hintText: l10n.mealSearchMeals,
              hintStyle: TextStyle(
                color: context.appColors.gray.withValues(alpha: 0.5),
              ),
            ),
          ),
        ),
        SizedBox(height: mediaWidth * 0.03),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                l10n.mealPlannerEmptyToday,
                style: TextStyle(
                  color: context.appColors.gray,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppConstants.fontFamilyPoppins,
                ),
              ),
            ),
          )
        else
          ListView.builder(
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              return _MealScheduleTile(
                entry: entry,
                onToggleDone: () async {
                  await onToggleDone(entry);
                },
                onEdit: () async {
                  await onEdit(entry);
                },
                onDelete: () async {
                  await onDelete(entry);
                },
              );
            },
          ),
      ],
    );
  }
}

class _MealScheduleTile extends StatelessWidget {
  const _MealScheduleTile({
    required this.entry,
    required this.onToggleDone,
    required this.onEdit,
    required this.onDelete,
  });

  final MealScheduleEntry entry;
  final VoidCallback onToggleDone;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: context.appColors.primaryColor4.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.restaurant,
              color: context.appColors.primaryText,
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
                    color: entry.done
                        ? context.appColors.gray
                        : context.appColors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: AppConstants.fontFamilyPoppins,
                    decoration: entry.done ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "${mealTypeLabel(l10n, entry.mealType)} | "
                  "${entry.calories} ${l10n.mealKcalUnit}",
                  style: TextStyle(
                    color: context.appColors.gray,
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
              color: entry.done
                  ? context.appColors.primaryText
                  : context.appColors.gray,
            ),
          ),
          IconButton(
            tooltip: l10n.profileEditButton,
            onPressed: onEdit,
            icon: Icon(Icons.edit_outlined, color: context.appColors.gray),
          ),
          IconButton(
            tooltip: l10n.mealPlannerDeleteMeal,
            onPressed: onDelete,
            icon: Icon(Icons.delete_outline, color: context.appColors.gray),
          ),
        ],
      ),
    );
  }
}
