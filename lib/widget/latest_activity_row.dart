import 'package:flutter/material.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

class LatestActivityRow extends StatelessWidget {
  final Map wObj;
  const LatestActivityRow({super.key, required this.wObj});

  @override
  Widget build(BuildContext context) {
    final bool isSmallScreen = Responsive.of(context).isCompact;
    final double imageSize = isSmallScreen ? 40 : 50;
    final double titleFontSize = isSmallScreen ? 12 : 14;
    final double timeFontSize = isSmallScreen ? 10 : 12;
    final l10n = AppLocalizations.of(context);
    final kcal = wObj["kcal"];
    // "kCal" is a standard symbol: identical in EN and AR, never translated.
    final kcalText = (kcal == null || kcal == '--') ? '--' : '$kcal kCal';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              wObj["image"].toString(),
              width: imageSize,
              height: imageSize,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  wObj["title"].toString(),
                  style: TextStyle(
                    color: AppColor.black,
                    fontSize: titleFontSize,
                    fontWeight: FontWeight.w700,
                    fontFamily: AppStrings.fontFamilyPoppins,
                  ),
                ),
                Text(
                  wObj["time"].toString(),
                  style: TextStyle(
                    color: AppColor.gray,
                    fontSize: timeFontSize,
                    fontFamily: AppStrings.fontFamilyBody,
                  ),
                ),
                Text(
                  '$kcalText | '
                  '${l10n.workoutRowDurationMinutes(wObj["duration"]?.toString() ?? '--')}',
                  style: TextStyle(
                    color: AppColor.gray,
                    fontSize: timeFontSize,
                    fontFamily: AppStrings.fontFamilyBody,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
