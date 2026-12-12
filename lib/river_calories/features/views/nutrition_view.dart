import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/river_calories/features/models/nutrition_model.dart';
import 'package:nutrifix/river_calories/features/viewmodels/nutrition_controller.dart';
import 'package:nutrifix/river_calories/features/widgets/nutrition_card.dart';

class NutritionViewNew extends ConsumerWidget {
  const NutritionViewNew({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final NutritionModelNew data = ref.watch(nutritionProvider).nutritionData;
    return Scaffold(
      appBar: context.appBar(
        leading: appBarBackButton(
          onTap: () {
            AppRoutes.pop(context);
          },
        ),
        title: context.appBarTitle(l10n.aiNutritionInformationTitle),
        actions: [
          IconButton(
            tooltip: l10n.save,
            icon: Icon(Icons.save,
                color: context.appColors.primaryText, size: 30),
            onPressed: ref.read(nutritionProvider.notifier).saveRequest,
          ),
          appBarMoreButton(
            onTap: () {
              AppRoutes.navigate(context, AppRoutes.selectView);
            },
          ),
        ],
      ),
      backgroundColor: context.appColors.backgroundColor,
      body: SingleChildScrollView(
        child: Center(
          child: NutritionCardNew(
            title: data.title,
            description: data.description,
            sugar: data.sugar,
            protein: data.protein,
            fibers: data.fibers,
            fats: data.fats,
          ),
        ),
      ),
    );
  }
}
