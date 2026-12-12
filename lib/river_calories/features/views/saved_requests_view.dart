import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/river_calories/features/models/nutrition_model.dart';
import 'package:nutrifix/river_calories/features/viewmodels/nutrition_controller.dart';
import 'package:nutrifix/river_calories/features/widgets/nutrition_card.dart';

class SavedRequestsView extends ConsumerWidget {
  const SavedRequestsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final List<NutritionModelNew> requests =
        ref.watch(nutritionProvider).savedRequests;
    return Scaffold(
      appBar: context.appBar(
        leading: appBarBackButton(
          onTap: () {
            AppRoutes.pop(context);
          },
        ),
        title: context.appBarTitle(l10n.aiSavedRequestsButton),
        actions: [
          appBarMoreButton(
            onTap: () {
              AppRoutes.navigate(context, AppRoutes.selectView);
            },
          ),
        ],
      ),
      backgroundColor: context.appColors.backgroundColor,
      body: requests.isEmpty
          ? Center(
              child: Text(
                l10n.aiNoSavedCalorieRequests,
                style: TextStyle(
                  color: context.appColors.gray,
                  fontSize: 14,
                  fontFamily: AppConstants.fontFamilyBody,
                ),
              ),
            )
          : ListView.builder(
              itemCount: requests.length,
              itemBuilder: (context, index) {
                final request = requests[index];
                return Dismissible(
                  key: ObjectKey(request),
                  confirmDismiss: (direction) =>
                      ref.read(nutritionProvider.notifier).deleteRequest(index),
                  onDismissed: (direction) {},
                  child: NutritionCardNew(
                    title: request.title,
                    description: request.description,
                    sugar: request.sugar,
                    protein: request.protein,
                    fibers: request.fibers,
                    fats: request.fats,
                  ),
                );
              },
            ),
    );
  }
}
