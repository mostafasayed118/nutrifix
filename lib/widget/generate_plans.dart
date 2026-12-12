import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/normal_button.dart';

class PlanGeneratorWidget extends StatelessWidget {
  const PlanGeneratorWidget({
    super.key,
    required this.titleText,
    required this.subTitleText,
    required this.onPressed,
  });

  final String titleText;
  final String subTitleText;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bool isSmallScreen = Responsive.of(context).isCompact;
    final double smallScreenFontSize = isSmallScreen ? 14 : 16;
    final double smallScreenSecondaryFontSize = isSmallScreen ? 12 : 13;
    final double smallScreenButtonWidth = isSmallScreen ? 100 : 110;
    final double smallScreenButtonHeight = isSmallScreen ? 25 : 35;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      decoration: BoxDecoration(
        color: context.appColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        decoration: BoxDecoration(
          color: context.appColors.primaryColor1.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titleText,
                    style: TextStyle(
                      color: context.appColors.black,
                      fontSize: smallScreenFontSize,
                      fontWeight: FontWeight.w600,
                      fontFamily: AppConstants.fontFamilyPoppins,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subTitleText,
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
                    text: l10n.planGenerate,
                    onPressed: onPressed,
                    backgroundColor: context.appColors.white,
                    widthSize: smallScreenButtonWidth,
                    heightSize: smallScreenButtonHeight,
                    borderColor: context.appColors.primaryText,
                    fontSize: smallScreenSecondaryFontSize,
                    fontWeight: FontWeight.w700,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
