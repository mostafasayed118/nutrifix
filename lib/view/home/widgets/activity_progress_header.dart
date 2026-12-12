import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

class ActivityProgressHeader extends StatelessWidget {
  const ActivityProgressHeader({
    super.key,
    required this.target,
    required this.monthly,
    required this.onRangeChanged,
  });

  final int target;
  final bool monthly;
  final ValueChanged<bool> onRangeChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context).activityProgress,
              style: TextStyle(
                color: context.appColors.black,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: AppConstants.fontFamilyPoppins,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${AppLocalizations.of(context).todayTarget}: $target',
              style: TextStyle(
                color: context.appColors.gray,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                fontFamily: AppConstants.fontFamilyBody,
              ),
            ),
          ],
        ),
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: context.appColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.appColors.primaryBorder),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton(
              value: monthly
                  ? AppLocalizations.of(context).monthly
                  : AppLocalizations.of(context).weekly,
              items: [
                AppLocalizations.of(context).weekly,
                AppLocalizations.of(context).monthly
              ]
                  .map(
                    (name) => DropdownMenuItem(
                      value: name,
                      child: Text(
                        name,
                        style: TextStyle(
                          color: context.appColors.gray,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          fontFamily: AppConstants.fontFamilyBody,
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                onRangeChanged(value == AppLocalizations.of(context).monthly);
              },
              icon: Icon(
                Icons.expand_more,
                color: context.appColors.primaryText,
              ),
              hint: Text(
                AppLocalizations.of(context).weekly,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: context.appColors.primaryText,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppConstants.fontFamilyBody,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
