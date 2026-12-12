import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/normal_button.dart';

/// Ideal-hours banner at the top of the sleep schedule.
class SleepIdealHoursCard extends StatelessWidget {
  const SleepIdealHoursCard({super.key, required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 10,
        horizontal: 20,
      ),
      child: Container(
        width: double.maxFinite,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: context.appColors.primaryColor4.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(20),
        ),
        // No fixed height: the copy wraps at large text scales and
        // the card grows with it instead of clipping.
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 15),
                  Text(
                    l10n.sleepIdealHours,
                    style: TextStyle(
                      color: context.appColors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      fontFamily: AppConstants.fontFamilyPoppins,
                    ),
                  ),
                  Text(
                    l10n.sleepDuration(8, 30),
                    style: TextStyle(
                      color: context.appColors.primaryColor2,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      fontFamily: AppConstants.fontFamilyBody,
                    ),
                  ),
                  const SizedBox(height: 12),
                  NormalButton(
                    textColor: context.appColors.primaryText,
                    text: l10n.sleepLearnMore,
                    onPressed: () {
                      AppRoutes.navigate(context, AppRoutes.learnMoreSleep);
                    },
                    backgroundColor: context.appColors.white,
                    widthSize: 95,
                    heightSize: 35,
                    borderColor: context.appColors.primaryText,
                    fontSize: 14,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Image.asset(
              AppAssets.sleepImage,
              width: width * 0.25,
            ),
          ],
        ),
      ),
    );
  }
}
