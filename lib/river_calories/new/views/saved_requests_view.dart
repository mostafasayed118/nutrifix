import '../../../app/app_routes.dart';
import 'package:nutrifix/river_calories/new/viewmodels/nutrition_controller.dart';
import 'package:nutrifix/river_calories/new/widgets/nutrition_card.dart';
import 'package:flutter/material.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';
import '../../../l10n/app_localizations.dart';
import '../models/nutrition_model.dart';

class SavedRequestsView extends ConsumerWidget {
  const SavedRequestsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final List<NutritionModelNew> requests =
        ref.watch(nutritionProvider).savedRequests;
    return Scaffold(
      appBar: appBar(
        leading: appBarBackButton(
          onTap: () {
            AppRoutes.pop(context);
          },
        ),
        title: appBarTitle(l10n.aiSavedRequestsButton),
        actions: [
          appBarMoreButton(
            onTap: () {
              AppRoutes.navigate(context, AppRoutes.selectView);
            },
          ),
        ],
      ),
      backgroundColor: AppColor.backgroundColor,
      body: requests.isEmpty
          ? Center(
              child: Text(
                l10n.aiNoSavedCalorieRequests,
                style: TextStyle(
                  color: AppColor.gray,
                  fontSize: 14,
                  fontFamily: AppStrings.fontFamilyBody,
                ),
              ),
            )
          : ListView.builder(
              itemCount: requests.length,
              itemBuilder: (context, index) {
                final request = requests[index];
                return Dismissible(
                  key: UniqueKey(),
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
