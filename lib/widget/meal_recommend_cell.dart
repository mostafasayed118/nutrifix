import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/meal_planner/models/meal_catalog_item.dart';
import 'package:nutrifix/widget/normal_button.dart';

class MealRecommendCell extends StatelessWidget {
  final MealCatalogItem fObj;
  final int index;
  final VoidCallback onPressed;
  const MealRecommendCell({
    super.key,
    required this.index,
    required this.fObj,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    bool isEvent = index % 2 == 0;
    return Container(
      margin: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: isEvent
            ? context.appColors.primaryColor4.withValues(alpha: 0.3)
            : context.appColors.primaryColor7.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final imageSize = constraints.hasBoundedWidth
                  ? constraints.maxWidth * 0.6
                  : 120.0;
              if (fObj.image.isEmpty) {
                return SizedBox(
                  width: imageSize,
                  height: imageSize * 0.85,
                );
              }
              return Image.asset(
                fObj.image,
                width: imageSize,
                height: imageSize * 0.85,
                fit: BoxFit.contain,
              );
            },
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Text(
              fObj.name,
              style: TextStyle(
                color: context.appColors.black,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontFamily: AppConstants.fontFamilyPoppins,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Text(
              "${fObj.size} | ${fObj.time} | ${fObj.kcal}",
              style: TextStyle(
                color: context.appColors.gray,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 15),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Align(
              alignment: Alignment.center,
              child: NormalButton(
                textColor: context.appColors.onPrimary,
                text: AppLocalizations.of(context).view,
                onPressed: onPressed,
                backgroundColor: isEvent
                    ? context.appColors.primaryColor4
                    : context.appColors.primarySurface,
                widthSize: 110,
                heightSize: 36,
                borderColor: isEvent
                    ? context.appColors.primaryColor4
                    : context.appColors.primarySurface,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
