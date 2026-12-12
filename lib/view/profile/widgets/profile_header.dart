import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/normal_button.dart';

/// Avatar, display name and edit action of the profile screen.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.initials,
    required this.displayName,
    required this.onEdit,
  });

  final String initials;
  final String displayName;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: context.appColors.primarySurface,
            borderRadius: BorderRadius.circular(30),
          ),
          alignment: Alignment.center,
          child: Text(
            initials.isEmpty ? '?' : initials,
            style: TextStyle(
              color: context.appColors.onPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              fontFamily: AppConstants.fontFamilyBody,
            ),
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                displayName,
                style: TextStyle(
                  color: context.appColors.black,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  fontFamily: AppConstants.fontFamilyKhand,
                ),
              ),
              Text(
                l10n.profileMemberLabel,
                style: TextStyle(
                  color: context.appColors.gray,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppConstants.fontFamilyBody,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          width: 80,
          height: 48,
          child: NormalButton(
            textColor: context.appColors.primaryText,
            text: l10n.profileEditButton,
            onPressed: onEdit,
            backgroundColor: context.appColors.white,
            widthSize: 80,
            heightSize: 48,
            borderColor: context.appColors.primaryText,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}
