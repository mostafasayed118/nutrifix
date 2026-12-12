import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.displayName});

  final String displayName;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${AppLocalizations.of(context).welcomeBack},",
                style: TextStyle(
                  color: context.appColors.gray,
                  fontSize: 12,
                  fontFamily: AppConstants.fontFamilyBody,
                ),
              ),
              Text(
                displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: context.appColors.black,
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                  fontFamily: AppConstants.fontFamilyBody,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () {
            AppRoutes.navigate(context, AppRoutes.notifications);
          },
          icon: Image.asset(
            AppAssets.notificationActiveIcon,
            width: 25,
            height: 25,
            fit: BoxFit.fitHeight,
          ),
        ),
      ],
    );
  }
}
