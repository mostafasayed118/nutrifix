import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/normal_button.dart';

class BmiHeroCard extends StatelessWidget {
  const BmiHeroCard({
    super.key,
    required this.l10n,
    required this.contentWidth,
    required this.height,
    required this.ringSize,
    required this.bmiValue,
  });

  final AppLocalizations l10n;
  final double contentWidth;
  final double height;
  final double ringSize;
  final double? bmiValue;

  String get _bmiHint {
    final bmi = bmiValue;
    if (bmi == null) {
      return l10n.homeBmiAddMeasurements;
    }
    if (bmi < 18.5) {
      return l10n.homeBmiUnderweight;
    }
    if (bmi < 25) {
      return l10n.homeNormalWeightHint;
    }
    if (bmi < 30) {
      return l10n.homeBmiOverweight;
    }
    if (bmi < 35) {
      return l10n.homeBmiObese;
    }
    return l10n.homeBmiExtremelyObese;
  }

  List<PieChartSectionData> _showingSections(BuildContext context) {
    // The filled arc follows the real BMI (0 when no BMI is known yet).
    final bmi = bmiValue;
    final filled = bmi == null ? 0.0 : (bmi / 40).clamp(0.0, 1.0).toDouble();
    return List.generate(2, (i) {
      var color0 = context.appColors.primaryColor1;

      switch (i) {
        case 0:
          return PieChartSectionData(
            color: color0,
            value: filled * 100,
            title: '',
            radius: 50,
            titlePositionPercentageOffset: 0.55,
          );
        case 1:
          return PieChartSectionData(
            color: context.appColors.lightGray,
            value: (1 - filled) * 100,
            title: '',
            radius: 42,
            titlePositionPercentageOffset: 0.55,
          );
        default:
          throw Error();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: context.appColors.primaryColor4,
        borderRadius: BorderRadius.circular(contentWidth * 0.075),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(
            AppAssets.homeImageBackgroundDots,
            height: height,
            width: double.maxFinite,
            fit: BoxFit.cover,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 25,
              vertical: 25,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context).bmi,
                        style: TextStyle(
                          color: context.appColors.onPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppConstants.fontFamilyBody,
                        ),
                      ),
                      Text(
                        _bmiHint,
                        style: TextStyle(
                          color: context.appColors.onPrimary
                              .withValues(alpha: 0.7),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppConstants.fontFamilyBody,
                        ),
                      ),
                      SizedBox(height: contentWidth * 0.05),
                      NormalButton(
                        textColor: context.appColors.primaryText,
                        text: AppLocalizations.of(context).viewMore,
                        onPressed: () {
                          AppRoutes.navigate(
                            context,
                            AppRoutes.homePageBmi,
                          );
                          //Function to go to BMI
                        },
                        backgroundColor: context.appColors.white,
                        widthSize: 120,
                        heightSize: 30,
                        borderColor: context.appColors.primaryText,
                        fontSize: 14,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: ringSize,
                  height: ringSize,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          pieTouchData: PieTouchData(
                            touchCallback: (
                              FlTouchEvent event,
                              pieTouchResponse,
                            ) {},
                          ),
                          startDegreeOffset: 250,
                          borderData: FlBorderData(show: false),
                          sectionsSpace: 1,
                          centerSpaceRadius: 0,
                          sections: _showingSections(context),
                        ),
                      ),
                      FractionallySizedBox(
                        widthFactor: 0.56,
                        heightFactor: 0.56,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: context.appColors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                bmiValue?.toStringAsFixed(1) ?? '--',
                                style: TextStyle(
                                  color: context.appColors.primaryText,
                                  fontFamily: AppConstants.fontFamilyBody,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                            ),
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
      ),
    );
  }
}
