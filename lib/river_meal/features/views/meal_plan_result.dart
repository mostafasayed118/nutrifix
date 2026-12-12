import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/river_meal/features/viewmodels/meal_plan_viewmodel.dart';
import 'package:nutrifix/widget/normal_button.dart';

// Page to display the generated meal plan
class MealPlanResult extends ConsumerWidget {
  const MealPlanResult({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final MealPlanState state = ref.watch(mealPlanProvider);
    final plan = state.plan;
    return Scaffold(
      appBar: context.appBar(
        leading: appBarBackButton(
          onTap: () {
            AppRoutes.pop(context);
          },
        ),
        title: context.appBarTitle(l10n.aiMealResultTitle),
        actions: [
          appBarMoreButton(
            onTap: () {
              AppRoutes.navigate(context, AppRoutes.selectView);
            },
          ),
        ],
      ),
      body: plan == null
          ? Center(
              child: Text(
                l10n.aiMealNoPlanGenerated,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: context.appColors.dangerText,
                  fontFamily: AppConstants.fontFamilyBody,
                ),
              ),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      plan.title,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: context.appColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      plan.subtitle,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: context.appColors.primaryColor4,
                        fontFamily: AppConstants.fontFamilyBody,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      plan.description,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: context.appColors.black,
                        fontFamily: AppConstants.fontFamilyBody,
                      ),
                    ),
                    const SizedBox(height: 20),
                    NormalButton(
                      textColor: context.appColors.primaryText,
                      text: l10n.save,
                      onPressed: () =>
                          ref.read(mealPlanProvider.notifier).saveMealPlan(),
                      backgroundColor: context.appColors.white,
                      widthSize: 300,
                      heightSize: 60,
                      borderColor: context.appColors.primaryText,
                      fontSize: 22,
                    ),
                    const SizedBox(height: 20),
                    NormalButton(
                      textColor: context.appColors.primaryText,
                      text: l10n.aiSavedRequestsButton,
                      onPressed: () {
                        // Navigate to saved requests page
                        AppRoutes.navigate(
                          context,
                          AppRoutes.mealSavedRequests,
                        );
                      },
                      backgroundColor: context.appColors.white,
                      widthSize: 300,
                      heightSize: 60,
                      borderColor: context.appColors.primaryText,
                      fontSize: 22,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
