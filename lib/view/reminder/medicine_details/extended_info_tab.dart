import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';

class ExtendedInfoTab extends StatelessWidget {
  const ExtendedInfoTab({
    super.key,
    required this.fieldTitle,
    required this.fieldInfo,
  });
  final String fieldTitle;
  final String fieldInfo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
          vertical: (MediaQuery.of(context).size.height * 0.02)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(
                bottom: (MediaQuery.of(context).size.height * 0.01)),
            child: Text(
              fieldTitle,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: context.appColors.primaryColor4,
                    fontWeight: FontWeight.w500,
                    fontFamily: AppConstants.fontFamilyBody,
                    fontSize: Responsive.of(context).resolveFontSize(12),
                  ),
            ),
          ),
          Text(
            fieldInfo,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: context.appColors.primaryText,
                  fontWeight: FontWeight.w700,
                  fontFamily: AppConstants.fontFamilyBody,
                  fontSize: Responsive.of(context).resolveFontSize(12),
                ),
          ),
        ],
      ),
    );
  }
}
