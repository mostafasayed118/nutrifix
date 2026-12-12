import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/view/meal_planner/models/meal_catalog_item.dart';

class PopularMealRow extends StatelessWidget {
  final MealCatalogItem mObj;
  const PopularMealRow({super.key, required this.mObj});

  @override
  Widget build(BuildContext context) {
    final bool isSmallScreen = Responsive.of(context).isCompact;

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
          if (mObj.image.isNotEmpty)
            Image.asset(
              mObj.image,
              width: isSmallScreen ? 40 : 50,
              height: isSmallScreen ? 40 : 50,
              fit: BoxFit.contain,
            )
          else
            SizedBox(
              width: isSmallScreen ? 40 : 50,
              height: isSmallScreen ? 40 : 50,
            ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mObj.name,
                  style: TextStyle(
                    color: context.appColors.black,
                    fontSize: isSmallScreen ? 14 : 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: AppConstants.fontFamilyPoppins,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  "${mObj.size} | ${mObj.time} | ${mObj.kcal}",
                  style: TextStyle(
                    color: context.appColors.gray,
                    fontSize: isSmallScreen ? 11 : 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
