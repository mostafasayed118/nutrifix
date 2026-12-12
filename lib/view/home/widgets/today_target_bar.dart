import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/normal_button.dart';

class TodayTargetBar extends StatelessWidget {
  const TodayTargetBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 15,
        horizontal: 15,
      ),
      decoration: BoxDecoration(
        color: context.appColors.primaryColor4.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              AppLocalizations.of(context).todayTarget,
              style: TextStyle(
                color: context.appColors.black,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                fontFamily: AppConstants.fontFamilyBody,
              ),
            ),
          ),
          const SizedBox(width: 8),
          NormalButton(
            textColor: context.appColors.primaryText,
            text: AppLocalizations.of(context).check,
            onPressed: () {
              AppRoutes.navigate(
                context,
                AppRoutes.activityTracker,
              );
            },
            backgroundColor: context.appColors.white,
            widthSize: 80,
            heightSize: 30,
            borderColor: context.appColors.primaryText,
            fontSize: 14,
          ),
        ],
      ),
    );
  }
}
