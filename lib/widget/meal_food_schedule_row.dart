import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';

/// Display data for one scheduled meal row.
class MealScheduleRowData {
  const MealScheduleRowData({
    required this.foodName,
    required this.timeLabel,
    required this.image,
  });

  final String foodName;
  final String timeLabel;
  final String image;
}

class MealFoodScheduleRow extends StatelessWidget {
  final MealScheduleRowData meal;
  final int index;
  const MealFoodScheduleRow(
      {super.key, required this.meal, required this.index});

  @override
  Widget build(BuildContext context) {
    final bool isEvenIndex = index % 2 == 0;
    final Color backgroundColor = isEvenIndex
        ? context.appColors.primaryColor4.withValues(alpha: 0.16)
        : context.appColors.primaryColor8.withValues(alpha: 0.25);

    final double screenWidth = MediaQuery.of(context).size.width;
    final double imageContainerSize = screenWidth * 0.1;
    final double imageSize = imageContainerSize * 0.8;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: imageContainerSize,
              width: imageContainerSize,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Image.asset(
                meal.image,
                width: imageSize,
                height: imageSize,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal.foodName,
                  style: TextStyle(
                    color: context.appColors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: AppConstants.fontFamilyPoppins,
                  ),
                ),
                Text(
                  meal.timeLabel,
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
      ),
    );
  }
}
