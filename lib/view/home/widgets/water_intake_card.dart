import 'package:dotted_dashed_line/dotted_dashed_line.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/controller/water_controller.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:simple_animation_progress_bar/simple_animation_progress_bar.dart';

class WaterIntakeCard extends StatelessWidget {
  const WaterIntakeCard({
    super.key,
    required this.waterController,
    required this.textController,
    required this.width,
  });

  final WaterController waterController;
  final TextEditingController textController;
  final double width;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // The card grows with the accessibility text scale; the water timeline
    // used to clip at 2.0.
    final double textScale = MediaQuery.textScalerOf(context).scale(1.0);
    return Container(
      height: width * 1.01 + (textScale - 1).clamp(0.0, 1.0) * 170,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 15,
      ),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: AppColor.shadow, blurRadius: 2),
        ],
      ),
      child: Row(
        children: [
          SimpleAnimationProgressBar(
            height: width * 0.84,
            width: width * 0.07,
            backgroundColor: AppColor.lightGray,
            foregroundColor: AppColor.primaryColor1,
            ratio: 0.5,
            direction: Axis.vertical,
            curve: Curves.fastLinearToSlowEaseIn,
            duration: const Duration(seconds: 5),
            borderRadius: BorderRadius.circular(12),
            gradientColor: LinearGradient(
              colors: AppColor.primaryG4,
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => AppRoutes.navigate(
                    context,
                    AppRoutes.waterTracker,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.waterIntake,
                        style: TextStyle(
                          color: AppColor.black,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppStrings.fontFamilyBody,
                        ),
                      ),
                      Obx(
                        () => Text(
                          waterController.litersText,
                          style: TextStyle(
                            color: AppColor.primaryText,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            fontFamily: AppStrings.fontFamilyPoppins,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  AppStrings.realTimeUpdates,
                  style: TextStyle(
                    color: AppColor.gray,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    fontFamily: AppStrings.fontFamilyPoppins,
                  ),
                ),
                Obx(() {
                  final waterTimeline = <Map<String, String>>[
                    {
                      'title': l10n.water,
                      'subtitle': '${waterController.totalMl} ml',
                    },
                    {
                      'title': AppStrings.todayTarget,
                      'subtitle': '${WaterController.dailyGoalMl} ml',
                    },
                  ];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: waterTimeline.map((waterObject) {
                      final isLast = waterObject == waterTimeline.last;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                margin: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                width: 10,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: AppColor.primaryColor1
                                      .withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(
                                    5,
                                  ),
                                ),
                              ),
                              if (!isLast)
                                DottedDashedLine(
                                  height: width * 0.078,
                                  width: 0,
                                  axis: Axis.vertical,
                                  dashColor: AppColor.primaryColor1.withValues(
                                    alpha: 0.5,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  waterObject['title'].toString(),
                                  style: TextStyle(
                                    color: AppColor.gray,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: AppStrings.fontFamilyBody,
                                  ),
                                ),
                                Text(
                                  waterObject['subtitle'].toString(),
                                  style: TextStyle(
                                    color: AppColor.primaryText,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: AppStrings.fontFamilyBody,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  );
                }),
                SizedBox(height: width * 0.001),
                TextField(
                  controller: textController,
                  cursorColor: AppColor.primaryBorder,
                  decoration: InputDecoration(
                    hintText: AppStrings.addMlHint,
                    hintStyle: TextStyle(
                      color: AppColor.primaryText,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      fontFamily: AppStrings.fontFamilyBody,
                    ),
                    suffixIcon: IconButton(
                      icon: Image.asset(
                        AppAssets.homeAddWaterIcon,
                      ),
                      color: AppColor.primaryText,
                      padding: const EdgeInsets.all(0),
                      onPressed: () {
                        final parsed = int.tryParse(
                          textController.text.trim(),
                        );
                        final ml = parsed == null || parsed <= 0
                            ? WaterController.glassMl
                            : parsed;
                        waterController.addMilliliters(ml);
                        textController.clear();
                        Get.snackbar(
                          AppStrings.waterIntake,
                          waterController.litersText,
                          duration: const Duration(seconds: 2),
                        );
                      },
                      tooltip: AppStrings.addWaterIntake,
                    ),
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                  ),
                  style: TextStyle(
                    color: AppColor.primaryText,
                    fontSize: 10.3,
                    fontWeight: FontWeight.w700,
                    fontFamily: AppStrings.fontFamilyBody,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
