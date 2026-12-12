import 'package:material_ui/material_ui.dart';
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
    final Widget bar = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
          child: NormalButton(
            textColor: context.appColors.primaryText,
            text: l10n.foodInfoAddToMeal(mealName),
            onPressed: onPressed,
            backgroundColor: context.appColors.white,
            widthSize: 315,
            heightSize: 60,
            borderColor: context.appColors.primaryText,
            fontSize: 20,
          ),
        ),
      ],
    );
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          // On wide landscape layouts the hero above can leave the hosting
          // stack only a few dozen pixels tall. The bar cannot shrink below
          // Material's 48px tap target, so scale it down instead of
          // overflowing when the space is too short.
          const double naturalHeight = 100;
          return Align(
            alignment: Alignment.bottomCenter,
            child: constraints.maxHeight < naturalHeight
                ? FittedBox(fit: BoxFit.scaleDown, child: bar)
                : bar,
          );
        },
      ),
    );
  }
}
