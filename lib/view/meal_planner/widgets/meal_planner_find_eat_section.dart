import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/meal_planner/models/meal_catalog_item.dart';
import 'package:nutrifix/widget/find_eat_cell.dart';

/// Horizontally scrolling "find something to eat" catalog strip.
class MealPlannerFindEatSection extends StatelessWidget {
  const MealPlannerFindEatSection({
    super.key,
    required this.l10n,
    required this.items,
    required this.stripHeight,
    required this.onOpen,
  });

  final AppLocalizations l10n;
  final List<MealCatalogItem> items;
  final double stripHeight;
  final ValueChanged<MealCatalogItem> onOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Text(
            l10n.mealPlannerFindSomethingToEat,
            style: TextStyle(
              color: context.appColors.black,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              fontFamily: AppConstants.fontFamilyPoppins,
            ),
          ),
        ),
        SizedBox(
          // The cells are forced to the viewport height; at 2.0 their copy
          // needs the extra room or the column clips.
          height: stripHeight,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 15.0),
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            itemBuilder: (context, index) {
              var fObj = items[index];
              return InkWell(
                onTap: () {
                  onOpen(fObj);
                },
                child: FindEatCell(
                  fObj: fObj,
                  index: index,
                  onSelect: () => onOpen(fObj),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
