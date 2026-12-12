import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/meal_planner/models/meal_catalog_item.dart';
import 'package:nutrifix/widget/normal_button.dart';

class FindEatCell extends StatelessWidget {
  final MealCatalogItem fObj;
  final int index;
  final VoidCallback onSelect;
  const FindEatCell({
    super.key,
    required this.index,
    required this.fObj,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    bool isEvent = index % 2 == 0;
    return Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isEvent
            ? context.appColors.primaryColor4.withValues(alpha: 0.3)
            : context.appColors.primaryColor7.withValues(alpha: 0.3),
        borderRadius: const BorderRadiusDirectional.only(
          topStart: Radius.circular(25),
          topEnd: Radius.circular(75),
          bottomStart: Radius.circular(25),
          bottomEnd: Radius.circular(25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: LayoutBuilder(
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
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Text(
              fObj.name,
              style: TextStyle(
                color: context.appColors.black,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Text(
              fObj.number,
              style: TextStyle(color: context.appColors.gray, fontSize: 12),
            ),
          ),
          const SizedBox(height: 15),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Align(
              alignment: Alignment.centerLeft,
              child: NormalButton(
                textColor: context.appColors.onPrimary,
                text: AppLocalizations.of(context).select,
                onPressed: onSelect,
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
