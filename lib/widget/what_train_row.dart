import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_detail_data.dart';
import 'package:nutrifix/view/workout_tracker/workout_detail_view.dart';
import 'package:nutrifix/widget/normal_button.dart';

class WhatTrainRow extends StatelessWidget {
  final WorkoutDetailData wObj;
  const WhatTrainRow({super.key, required this.wObj});

  @override
  Widget build(BuildContext context) {
    final bool isSmallScreen = Responsive.of(context).isCompact;
    final double smallScreenFontSize = isSmallScreen ? 12 : 15;
    final double smallScreenSecondaryFontSize = isSmallScreen ? 11 : 13;
    final double smallScreenButtonWidth = isSmallScreen ? 90 : 110;
    final double smallScreenButtonHeight = isSmallScreen ? 25 : 35;
    final double smallScreenImageSize = isSmallScreen ? 70 : 90;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      decoration: BoxDecoration(
        color: context.appColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        decoration: BoxDecoration(
          color: context.appColors.primaryColor4.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    wObj.title,
                    style: TextStyle(
                      color: context.appColors.black,
                      fontSize: smallScreenFontSize,
                      fontWeight: FontWeight.w600,
                      fontFamily: AppConstants.fontFamilyPoppins,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${wObj.exercisesLabel} | ${wObj.time} ",
                    style: TextStyle(
                      color: context.appColors.gray.withValues(alpha: 0.8),
                      fontSize: smallScreenSecondaryFontSize,
                      fontFamily: AppConstants.fontFamilyBody,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 15),
                  NormalButton(
                    textColor: context.appColors.primaryText,
                    text: AppLocalizations.of(context).viewMore,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            return WorkoutDetailView(dObj: wObj);
                          },
                        ),
                      );
                    },
                    backgroundColor: context.appColors.white,
                    widthSize: smallScreenButtonWidth,
                    heightSize: smallScreenButtonHeight,
                    borderColor: context.appColors.primaryText,
                    fontSize: smallScreenSecondaryFontSize,
                    fontWeight: FontWeight.w500,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 15),
            ClipRRect(
              borderRadius: BorderRadius.circular(40),
              child: wObj.image.isEmpty
                  ? SizedBox(
                      width: smallScreenImageSize,
                      height: smallScreenImageSize,
                    )
                  : Image.asset(
                      wObj.image,
                      width: smallScreenImageSize,
                      height: smallScreenImageSize,

                      // fit: BoxFit.cover,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
