import '../../../app/app_routes.dart';
import 'package:nutrifix/river_calories/new/viewmodels/nutrition_controller.dart';
import 'package:nutrifix/river_calories/new/widgets/nutrition_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';
import '../../../l10n/app_localizations.dart';

class SavedRequestsView extends StatelessWidget {
  final NutritionControllerNew controller = Get.find();

  SavedRequestsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        centerTitle: true,
        elevation: 0,
        leading: InkWell(
          onTap: () {
            AppRoutes.pop(context);
          },
          child: Container(
            margin: const EdgeInsets.all(8),
            height: 40,
            width: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              // color: TColor.lightGray,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Image.asset(
              AppAssets.leftArrowIcon,
              width: 30,
              height: 30,
              fit: BoxFit.contain,
            ),
          ),
        ),
        title: Text(
          l10n.aiSavedRequestsButton,
          style: TextStyle(
            color: AppColor.black,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            fontFamily: AppStrings.fontFamilyPoppins,
          ),
        ),
        actions: [
          InkWell(
            onTap: () {
              AppRoutes.navigate(context, AppRoutes.selectView);
            },
            child: Container(
              margin: const EdgeInsets.all(8),
              height: 40,
              width: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                // color: TColor.lightGray,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Image.asset(
                AppAssets.twoDotsIcon,
                width: 30,
                height: 30,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
      backgroundColor: AppColor.backgroundColor,
      body: Obx(
        () => controller.savedRequests.isEmpty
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
                itemCount: controller.savedRequests.length,
                itemBuilder: (context, index) {
                  final request = controller.savedRequests[index];
                  return Dismissible(
                    key: UniqueKey(),
                    confirmDismiss: (direction) =>
                        controller.deleteRequest(index),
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
      ),
    );
  }
}
