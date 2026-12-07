import 'package:flutter/material.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/normal_button.dart';

/// Bottom CTA that adds the food to a meal of the day.
class FoodInfoAddToMealBar extends StatelessWidget {
  const FoodInfoAddToMealBar({
    super.key,
    required this.l10n,
    required this.mealName,
    required this.onPressed,
  });

  final AppLocalizations l10n;
  final String mealName;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 20,
            ),
            child: NormalButton(
              textColor: AppColor.primaryText,
              text: l10n.foodInfoAddToMeal(mealName),
              onPressed: onPressed,
              backgroundColor: AppColor.white,
              widthSize: 315,
              heightSize: 60,
              borderColor: AppColor.primaryText,
              fontSize: 20,
            ),
          ),
        ],
      ),
    );
  }
}
