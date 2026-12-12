import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';

class PanelTitle extends StatelessWidget {
  const PanelTitle({super.key, required this.title, required this.isRequired});
  final String title;
  final bool isRequired;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(top: (MediaQuery.of(context).size.height * 0.02)),
      child: Text.rich(
        TextSpan(
          children: <TextSpan>[
            TextSpan(
              text: title,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: context.appColors.black,
                    fontFamily: AppConstants.fontFamilyBody,
                    fontWeight: FontWeight.w700,
                    fontSize: Responsive.of(context).resolveFontSize(13),
                  ),
            ),
            TextSpan(
              text: isRequired ? " *" : "",
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: context.appColors.red,
                    fontFamily: AppConstants.fontFamilyBody,
                    fontWeight: FontWeight.w700,
                    fontSize: Responsive.of(context).resolveFontSize(13),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
