import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

/// Confirm button of the medicine entry form.
class NewEntrySubmitButton extends StatelessWidget {
  const NewEntrySubmitButton({
    super.key,
    required this.l10n,
    required this.onPressed,
  });

  final AppLocalizations l10n;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          left: (MediaQuery.of(context).size.width * 0.08),
          right: (MediaQuery.of(context).size.width * 0.08)),
      child: SizedBox(
        width: (MediaQuery.of(context).size.width * 0.8),
        height: 48,
        child: Container(
          decoration: BoxDecoration(
            color: context.appColors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: context.appColors.primaryColor1,
                blurRadius: 4,
              ),
            ],
          ),
          child: TextButton(
            style: TextButton.styleFrom(
              backgroundColor: context.appColors.white,
            ),
            onPressed: onPressed,
            child: Center(
              child: Text(
                l10n.confirm,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: context.appColors.primaryText,
                      fontFamily: AppConstants.fontFamilyBody,
                      fontWeight: FontWeight.w700,
                      fontSize: Responsive.of(context).resolveFontSize(18),
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
