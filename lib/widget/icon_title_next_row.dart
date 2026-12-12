import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';

class IconTitleNextRow extends StatelessWidget {
  final String icon;
  final String title;
  final String time;
  final VoidCallback? onPressed;
  final Color color;
  const IconTitleNextRow({
    super.key,
    required this.icon,
    required this.title,
    required this.time,
    this.onPressed,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSmallScreen = Responsive.of(context).isCompact;

    return InkWell(
      onTap: onPressed,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 15),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: isSmallScreen ? 25 : 30,
              height: isSmallScreen ? 25 : 30,
              alignment: Alignment.center,
              child: Image.asset(
                icon,
                width: isSmallScreen ? 12 : 18,
                height: isSmallScreen ? 12 : 18,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: context.appColors.gray,
                  fontSize: isSmallScreen ? 11 : 13,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppConstants.fontFamilyBody,
                ),
              ),
            ),
            SizedBox(
              width: isSmallScreen ? 80 : 120,
              child: Text(
                time,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: context.appColors.gray,
                  fontSize: isSmallScreen ? 10 : 12,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppConstants.fontFamilyBody,
                ),
              ),
            ),
            if (onPressed != null) ...[
              const SizedBox(width: 8),
              SizedBox(
                width: isSmallScreen ? 20 : 25,
                height: isSmallScreen ? 20 : 25,
                child: Container(
                  width: isSmallScreen ? 20 : 25,
                  height: isSmallScreen ? 20 : 25,
                  alignment: Alignment.center,
                  child: Image.asset(
                    AppAssets.rightArrowBlackIcon,
                    width: isSmallScreen ? 10 : 12,
                    height: isSmallScreen ? 10 : 12,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
