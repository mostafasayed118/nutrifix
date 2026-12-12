import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/river_calories/features/viewmodels/nutrition_controller.dart';
import 'package:nutrifix/river_calories/features/widgets/loader.dart';
import 'package:nutrifix/widget/ai_model_dropdown.dart';
import 'package:nutrifix/widget/normal_button.dart';

class HomeViewNew extends ConsumerWidget {
  const HomeViewNew({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final NutritionState state = ref.watch(nutritionProvider);
    return Scaffold(
      appBar: context.appBar(
        leading: appBarBackButton(
          onTap: () {
            AppRoutes.pop(context);
          },
        ),
        title: context.appBarTitle(l10n.aiCaloriesScannerTitle, fontSize: 18),
        actions: [
          IconButton(
            icon: Icon(Icons.list,
                color: context.appColors.primaryText, size: 30),
            onPressed: () {
              AppRoutes.navigate(context, AppRoutes.nutritionSavedRequests);
            },
          ),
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
            const SizedBox(width: 300, child: AiModelDropdown()),
            const SizedBox(height: 20),
            NormalButton(
              textColor: context.appColors.primaryText,
              text: l10n.aiCaloriesCaptureImage,
              onPressed: () =>
                  ref.read(nutritionProvider.notifier).captureImage(
                        context,
                        navigatorId: AppRoutes.navigatorIdOf(context),
                      ),
              backgroundColor: context.appColors.white,
              widthSize: 300,
              heightSize: 60,
              borderColor: context.appColors.primaryText,
              fontSize: 22,
            ),
            const SizedBox(height: 20),
            NormalButton(
              textColor: context.appColors.primaryText,
              text: l10n.aiCaloriesLoadGallery,
              onPressed: () => ref.read(nutritionProvider.notifier).loadImage(
                    context,
                    navigatorId: AppRoutes.navigatorIdOf(context),
                  ),
              backgroundColor: context.appColors.white,
              widthSize: 300,
              heightSize: 60,
              borderColor: context.appColors.primaryText,
              fontSize: 22,
            ),
            const SizedBox(height: 20),
            if (state.isLoading) const LoaderNew(),
          ],
        ),
      ),
    );
  }
}
