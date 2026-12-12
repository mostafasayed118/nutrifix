import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/normal_button.dart';

class HomePageWorkout extends StatelessWidget {
  const HomePageWorkout({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: context.appBar(
        leading: appBarBackButton(
          onTap: () {
            AppRoutes.pop(context);
          },
        ),
        title: context.appBarTitle(l10n.aiWorkoutHomeTitle),
        actions: [
          appBarMoreButton(
            onTap: () {
              AppRoutes.navigate(context, AppRoutes.selectView);
            },
          ),
        ],
      ),
      backgroundColor: context.appColors.backgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            NormalButton(
              textColor: context.appColors.primaryText,
              text: l10n.aiWorkoutGenerateButton,
              onPressed: () =>
                  AppRoutes.navigate(context, AppRoutes.workoutPlanForm),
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
              onPressed: () =>
                  AppRoutes.navigate(context, AppRoutes.workoutSavedRequests),
              backgroundColor: context.appColors.white,
              widthSize: 300,
              heightSize: 60,
              borderColor: context.appColors.primaryText,
              fontSize: 22,
            ),
          ],
        ),
      ),
    );
  }
}
