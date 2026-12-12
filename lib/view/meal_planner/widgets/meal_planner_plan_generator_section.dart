import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/generate_plans.dart';

/// Plan generator block of the meal planner.
class MealPlannerPlanGeneratorSection extends StatelessWidget {
  const MealPlannerPlanGeneratorSection({
    super.key,
    required this.l10n,
    required this.height,
    required this.onPressed,
  });

  final AppLocalizations l10n;
  final double height;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Text(
            l10n.mealPlannerPlanGenerator,
            style: TextStyle(
              color: context.appColors.black,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              fontFamily: AppConstants.fontFamilyPoppins,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: SizedBox(
            height: height,
            child: PlanGeneratorWidget(
              titleText: l10n.mealPlannerPlanGenerator,
              subTitleText: l10n.mealPlannerCustomizedPlans,
              onPressed: onPressed,
            ),
          ),
        ),
      ],
    );
  }
}
