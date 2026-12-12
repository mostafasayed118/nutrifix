import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/controller/bmi_controller.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/react_button.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class ResultPage extends ConsumerWidget {
  const ResultPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final l10n = AppLocalizations.of(context);
    final BmiState bmiController = ref.watch(bmiProvider);
    final hasResult = bmiController.bmi.isNotEmpty;
    // Band labels are stored as internal keys; localize at render time.
    final bandLabel = switch (bmiController.bmiStatus) {
      'UnderWeight' => l10n.bmiBandUnderweight,
      'Normal' => l10n.bmiBandNormal,
      'OverWeight' => l10n.bmiBandOverweight,
      'OBESE' => l10n.bmiBandObese,
      'Extremely OBESE' => l10n.bmiBandExtremelyObese,
      _ => bmiController.bmiStatus,
    };
    final hMeter = bmiController.height / 100;
    final lowKg = (18.5 * hMeter * hMeter).toStringAsFixed(1);
    final highKg = (25 * hMeter * hMeter).toStringAsFixed(1);
    return SafeArea(
      child: Scaffold(
        appBar: context.appBar(
          leading: appBarBackButton(
            margin: EdgeInsets.all(screenWidth * 0.02),
            screenWidth: screenWidth,
            onTap: () {
              Navigator.pop(context);
            },
          ),
          title: context.appBarTitle(AppLocalizations.of(context).titleBmi,
              fontSize: screenWidth * 0.05),
          actions: [
            appBarMoreButton(
              margin: EdgeInsets.all(screenWidth * 0.02),
              screenWidth: screenWidth,
              onTap: () {
                AppRoutes.navigateToSelectView(context);
              },
            ),
          ],
        ),
        body: Padding(
          padding: EdgeInsets.all(screenWidth * 0.02),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: screenHeight * 0.02),
                  Row(
                    children: [
                      Flexible(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: screenWidth * 0.02,
                          ),
                          child: Text(
                            l10n.bmiYourBmiIsTitle,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 28,
                              color: bmiController
                                  .statusTextColor(context.appColors),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  SizedBox(
                    height: screenHeight * 0.4,
                    child: CircularPercentIndicator(
                      animationDuration: 1000,
                      footer: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.02,
                        ),
                        child: Text(
                          hasResult ? bandLabel : l10n.bmiCalculateFirst,
                          style: TextStyle(
                            color: bmiController
                                .statusTextColor(context.appColors),
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      radius: screenWidth * 0.3,
                      lineWidth: screenWidth * 0.06,
                      animation: true,
                      circularStrokeCap: CircularStrokeCap.round,
                      percent: (bmiController.tempBmi / 100).clamp(0.0, 1.0),
                      center: Text(
                        hasResult ? bmiController.bmi : '--',
                        style: TextStyle(
                          color:
                              bmiController.statusTextColor(context.appColors),
                          fontSize: 50,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      progressColor:
                          bmiController.statusColor(context.appColors),
                      backgroundColor: bmiController
                          .statusColor(context.appColors)
                          .withValues(
                            alpha: 0.2,
                          ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Container(
                    decoration: BoxDecoration(
                      color: context.appColors.primaryColor1
                          .withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: EdgeInsets.all(screenWidth * 0.02),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(child: Text(l10n.bmiYourBmiIs)),
                            Flexible(
                              child: Text(
                                hasResult
                                    ? "${bmiController.bmi} ${l10n.bmiPerSquareMeter}"
                                    : '--',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: screenHeight * 0.01),
                        Text(
                          hasResult
                              ? l10n.bmiCategoryAdvice(bandLabel, lowKg, highKg)
                              : l10n.bmiCalculateFirst,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  MyReactButton(
                    onPress: () {
                      Navigator.of(context).pop();
                    },
                    btnName: AppLocalizations.of(context).done,
                    icon: Icons.arrow_back_ios_new_outlined,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
