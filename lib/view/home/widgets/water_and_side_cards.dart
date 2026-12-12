import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/home/dashboard_stats.dart';
import 'package:nutrifix/view/home/widgets/water_intake_card.dart';
import 'package:simple_circular_progress_bar/simple_circular_progress_bar.dart';

class WaterAndSideCards extends StatelessWidget {
  const WaterAndSideCards({
    super.key,
    required this.l10n,
    required this.stats,
    required this.contentWidth,
    required this.textController,
    required this.caloriesProgress,
  });

  final AppLocalizations l10n;
  final DashboardStats stats;
  final double contentWidth;
  final TextEditingController textController;
  final ValueNotifier<double> caloriesProgress;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: WaterIntakeCard(
            textController: textController,
            width: contentWidth,
          ),
        ),
        SizedBox(width: contentWidth * 0.05),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 20,
                ),
                width: double.maxFinite,
                height: (contentWidth * 0.47).clamp(200.0, 320.0),
                decoration: BoxDecoration(
                  color: context.appColors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: context.appColors.shadow, blurRadius: 2),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.homeNextAlarm,
                      style: TextStyle(
                        color: context.appColors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFamily: AppConstants.fontFamilyPoppins,
                      ),
                    ),
                    Text(
                      stats.nextAlarmLabel,
                      style: TextStyle(
                        color: context.appColors.primaryText,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        fontFamily: AppConstants.fontFamilyBody,
                      ),
                    ),
                    // The illustration yields to the copy at large
                    // text scales instead of pushing past the card.
                    const SizedBox(height: 8),
                    Flexible(
                      child: Image.asset(
                        AppAssets.homeImageTSleepGraph,
                        width: double.maxFinite,
                        fit: BoxFit.fitWidth,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: contentWidth * 0.05),
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 25,
                  horizontal: 20,
                ),
                width: double.maxFinite,
                height: (contentWidth * 0.45).clamp(200.0, 320.0),
                decoration: BoxDecoration(
                  color: context.appColors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: context.appColors.shadow, blurRadius: 2),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).calories,
                      style: TextStyle(
                        color: context.appColors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFamily: AppConstants.fontFamilyPoppins,
                      ),
                    ),
                    Text(
                      '${stats.caloriesConsumed} kCal',
                      style: TextStyle(
                        color: context.appColors.primaryText,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        fontFamily: AppConstants.fontFamilyBody,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      alignment: Alignment.center,
                      child: SizedBox(
                        width: (contentWidth * 0.2).clamp(40.0, 90.0),
                        height: (contentWidth * 0.2).clamp(40.0, 90.0),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: (contentWidth * 0.15).clamp(30.0, 70.0),
                              height: (contentWidth * 0.15).clamp(30.0, 70.0),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: context.appColors.primaryG1,
                                ),
                                borderRadius: BorderRadius.circular(
                                  contentWidth * 0.075,
                                ),
                              ),
                              child: FittedBox(
                                child: Text(
                                  '${stats.caloriesRemaining}kCal\nLeft',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: context.appColors.onPrimary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: AppConstants.fontFamilyBody,
                                  ),
                                ),
                              ),
                            ),
                            SimpleCircularProgressBar(
                              progressStrokeWidth: 10,
                              backStrokeWidth: 10,
                              startAngle: -180,
                              progressColors: context.appColors.primaryG1,
                              valueNotifier: caloriesProgress,
                              backColor: context.appColors.lightGray,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
