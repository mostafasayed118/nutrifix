import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';

class SettingRow extends StatelessWidget {
  final String icon;
  final String title;
  final VoidCallback onPressed;

  const SettingRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSmallScreen = Responsive.of(context).isCompact;

    return Semantics(
      button: true,
      label: title,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            height: isSmallScreen ? 50 : 48,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  icon,
                  height: isSmallScreen ? 30 : 15,
                  width: isSmallScreen ? 30 : 15,
                  fit: BoxFit.contain,
                ),
                SizedBox(width: isSmallScreen ? 20 : 15),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: context.appColors.black,
                      fontSize: isSmallScreen ? 16 : 12,
                      fontFamily: AppConstants.fontFamilyBody,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Image.asset(
                  AppAssets.rightArrowNormalIcon,
                  height: isSmallScreen ? 36 : 18,
                  width: isSmallScreen ? 36 : 18,
                  fit: BoxFit.contain,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
