import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';

class TitleSubtitleCell extends StatelessWidget {
  final String title;
  final String subtitle;
  const TitleSubtitleCell({
    super.key,
    required this.title,
    required this.subtitle,
  });

  static final borderRadius = BorderRadius.circular(12);

  @override
  Widget build(BuildContext context) {
    final boxShadow = [
      BoxShadow(color: context.appColors.shadow, blurRadius: 2)
    ];
    final mediaQuery = MediaQuery.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: context.appColors.white,
        borderRadius: borderRadius,
        boxShadow: boxShadow,
      ),
      child: Column(
        children: [
          Text(
            title,
            style: textTheme.titleLarge?.copyWith(
              color: context.appColors.primaryColor4,
              fontWeight: FontWeight.w600,
              fontSize: 14,
              fontFamily: AppConstants.fontFamilyBody,
            ),
          ),
          SizedBox(height: mediaQuery.size.height * 0.01),
          Text(
            subtitle,
            style: textTheme.bodyMedium?.copyWith(
              color: context.appColors.gray,
              fontSize: 12,
              fontFamily: AppConstants.fontFamilyBody,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
