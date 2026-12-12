import 'package:material_ui/material_ui.dart';

import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/view/meal_planner/models/meal_catalog_item.dart';

class MealCategoryCell extends StatelessWidget {
  final MealCatalogItem cObj;
  final int index;
  const MealCategoryCell({super.key, required this.index, required this.cObj});

  @override
  Widget build(BuildContext context) {
    bool isEvent = index % 2 == 0;
    final double containerWidth = MediaQuery.of(context).size.width * 0.2;
    final double imageSide = containerWidth * 0.4375;

    return Container(
      margin: const EdgeInsets.all(4),
      width: containerWidth,
      decoration: BoxDecoration(
        color: isEvent
            ? context.appColors.primaryColor4.withValues(alpha: 0.3)
            : context.appColors.primaryColor7.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Flexible: the image yields height to the label when the strip is
          // shorter than the natural image plus the text.
          Flexible(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17.5),
              child: Container(
                decoration: BoxDecoration(
                  color: context.appColors.white,
                  borderRadius: BorderRadius.circular(17.5),
                ),
                child: cObj.image.isEmpty
                    ? SizedBox(width: imageSide, height: imageSide)
                    : Image.asset(
                        cObj.image,
                        width: imageSide,
                        height: imageSide,
                        fit: BoxFit.contain,
                      ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            child: Text(
              cObj.name,
              maxLines: 1,
              style: TextStyle(
                color: context.appColors.black,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
