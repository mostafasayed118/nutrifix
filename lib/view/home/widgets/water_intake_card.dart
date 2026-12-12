import 'package:dotted_dashed_line/dotted_dashed_line.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/controller/water_controller.dart';
import 'package:nutrifix/core/ui/app_feedback.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:simple_animation_progress_bar/simple_animation_progress_bar.dart';

class WaterIntakeCard extends ConsumerWidget {
  const WaterIntakeCard({
    super.key,
    required this.textController,
    required this.width,
  });

  final TextEditingController textController;
  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    ref.watch(waterProvider);
    final WaterController waterController = ref.read(waterProvider.notifier);
    final List<Map<String, String>> waterTimeline = <Map<String, String>>[
      {'title': l10n.water, 'subtitle': '${waterController.totalMl} ml'},
      {
        'title': AppLocalizations.of(context).todayTarget,
        'subtitle': '${WaterController.dailyGoalMl} ml',
      },
    ];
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
        color: context.appColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: context.appColors.shadow, blurRadius: 2),
        ],
      ),
      child: Row(
        children: [
          SimpleAnimationProgressBar(
            height: width * 0.84,
            width: width * 0.07,
            backgroundColor: context.appColors.lightGray,
            foregroundColor: context.appColors.primaryColor1,
            ratio: waterController.progress,
            direction: Axis.vertical,
            curve: Curves.fastLinearToSlowEaseIn,
            duration: const Duration(seconds: 5),
            borderRadius: BorderRadius.circular(12),
            gradientColor: LinearGradient(
              colors: context.appColors.primaryG4,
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
                  behavior: HitTestBehavior.opaque,
                  onTap: () => AppRoutes.navigate(
                    context,
                    AppRoutes.waterTracker,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context).waterIntake,
                          style: TextStyle(
                            color: context.appColors.black,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            fontFamily: AppConstants.fontFamilyBody,
                          ),
                        ),
                        Text(
                          l10n.waterLiters(
                            waterController.litersValue.toStringAsFixed(1),
                          ),
                          style: TextStyle(
                            color: context.appColors.primaryText,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            fontFamily: AppConstants.fontFamilyPoppins,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  AppLocalizations.of(context).realTimeUpdates,
                  style: TextStyle(
                    color: context.appColors.gray,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    fontFamily: AppConstants.fontFamilyPoppins,
                  ),
                ),
                Column(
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
                                color: context.appColors.primaryColor1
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
                                dashColor:
                                    context.appColors.primaryColor1.withValues(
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
                                  color: context.appColors.gray,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: AppConstants.fontFamilyBody,
                                ),
                              ),
                              Text(
                                waterObject['subtitle'].toString(),
                                style: TextStyle(
                                  color: context.appColors.primaryText,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: AppConstants.fontFamilyBody,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
                SizedBox(height: width * 0.001),
                TextField(
                  controller: textController,
                  cursorColor: context.appColors.primaryBorder,
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context).addMlHint,
                    hintStyle: TextStyle(
                      color: context.appColors.primaryText,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      fontFamily: AppConstants.fontFamilyBody,
                    ),
                    suffixIcon: IconButton(
                      icon: Image.asset(
                        AppAssets.homeAddWaterIcon,
                      ),
                      color: context.appColors.primaryText,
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
                        showAppSnackBar(
                          AppLocalizations.of(context).waterIntake,
                          l10n.waterLiters(
                            waterController.litersValue.toStringAsFixed(1),
                          ),
                        );
                      },
                      tooltip: AppLocalizations.of(context).addWaterIntake,
                    ),
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                  ),
                  style: TextStyle(
                    color: context.appColors.primaryText,
                    fontSize: 10.3,
                    fontWeight: FontWeight.w700,
                    fontFamily: AppConstants.fontFamilyBody,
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
