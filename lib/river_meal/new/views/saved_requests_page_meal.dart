import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widget/normal_button.dart';
import '../viewmodels/meal_plan_viewmodel.dart';

// Page to display saved meal plans
class SavedRequestsMealPage extends StatefulWidget {
  const SavedRequestsMealPage({super.key});

  @override
  State<SavedRequestsMealPage> createState() => _SavedRequestsMealPageState();
}

class _SavedRequestsMealPageState extends State<SavedRequestsMealPage> {
  final MealPlanViewModel viewModelMeal = Get.find<MealPlanViewModel>();

  /// The view model is not reactive, so the list lives in state: deleting the
  /// last plan now flips the page to its empty state immediately.
  late var saveMealPlan = viewModelMeal.getSavedMealPlans();

  void _reload() {
    setState(() => saveMealPlan = viewModelMeal.getSavedMealPlans());
  }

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
      body: saveMealPlan.isEmpty
          ? Center(
              child: Text(
                l10n.aiNoSavedMealPlans,
                style: TextStyle(
                  color: AppColor.gray,
                  fontSize: 14,
                  fontFamily: AppStrings.fontFamilyBody,
                ),
              ),
            )
          : ListView.builder(
              itemCount: saveMealPlan.length,
              itemBuilder: (context, index) {
                final mealPlan = saveMealPlan[index];
                return ListTile(
                  title: Text(
                    mealPlan.title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: AppStrings.fontFamilyBody,
                      color: AppColor.primaryColor4,
                    ),
                  ),
                  subtitle: Text(
                    mealPlan.subtitle,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      fontFamily: AppStrings.fontFamilyBody,
                      color: AppColor.primaryText,
                    ),
                  ),
                  trailing: IconButton(
                    // tooltip: 'Delete',
                    icon: Icon(Icons.delete,
                        color: AppColor.dangerText, size: 30),
                    onPressed: () async {
                      final deleted = await viewModelMeal.deleteMealPlan(index);
                      if (!deleted || !mounted) {
                        return;
                      }
                      _reload();
                    },
                  ),
                  onTap: () {
                    Get.dialog(
                      AlertDialog(
                        backgroundColor: AppColor.backgroundColor,
                        title: Text(
                          mealPlan.title,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: AppStrings.fontFamilyBody,
                            color: AppColor.primaryColor4,
                          ),
                        ),
                        content: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                mealPlan.subtitle,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: AppStrings.fontFamilyBody,
                                  color: AppColor.primaryText,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                mealPlan.description,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: AppColor.black,
                                  fontFamily: AppStrings.fontFamilyBody,
                                ),
                              ),
                            ],
                          ),
                        ),
                        actions: [
                          NormalButton(
                            textColor: AppColor.primaryText,
                            text: l10n.close,
                            onPressed: () => Get.back(),
                            backgroundColor: AppColor.white,
                            widthSize: 60,
                            heightSize: 20,
                            borderColor: AppColor.primaryText,
                            fontSize: 18,
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
