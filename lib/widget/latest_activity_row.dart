import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

/// Typed data for one latest-activity row.
class LatestActivityData {
  const LatestActivityData({
    this.image = '',
    this.title = '',
    this.time = '',
    this.kcal,
    this.duration,
  });

  final String image;
  final String title;
  final String time;

  /// Calories as display text; null or `--` renders as `--`.
  final String? kcal;

  /// Duration minutes as display text; null renders as `--`.
  final String? duration;

  factory LatestActivityData.fromMap(Map<String, dynamic> map) {
    return LatestActivityData(
      image: map['image']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      time: map['time']?.toString() ?? '',
      kcal: map['kcal']?.toString(),
      duration: map['duration']?.toString(),
    );
  }
}

class LatestActivityRow extends StatelessWidget {
  final LatestActivityData wObj;
  const LatestActivityRow({super.key, required this.wObj});

  @override
  Widget build(BuildContext context) {
    final bool isSmallScreen = Responsive.of(context).isCompact;
    final double imageSize = isSmallScreen ? 40 : 50;
    final double titleFontSize = isSmallScreen ? 12 : 14;
    final double timeFontSize = isSmallScreen ? 10 : 12;
    final l10n = AppLocalizations.of(context);
    final kcal = wObj.kcal;
    // "kCal" is a standard symbol: identical in EN and AR, never translated.
    final kcalText =
        (kcal == null || kcal.isEmpty || kcal == '--') ? '--' : '$kcal kCal';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: wObj.image.isEmpty
                ? SizedBox(width: imageSize, height: imageSize)
                : Image.asset(
                    wObj.image,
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
                  wObj.title,
                  style: TextStyle(
                    color: context.appColors.black,
                    fontSize: titleFontSize,
                    fontWeight: FontWeight.w700,
                    fontFamily: AppConstants.fontFamilyPoppins,
                  ),
                ),
                Text(
                  wObj.time,
                  style: TextStyle(
                    color: context.appColors.gray,
                    fontSize: timeFontSize,
                    fontFamily: AppConstants.fontFamilyBody,
                  ),
                ),
                Text(
                  '$kcalText | '
                  '${l10n.workoutRowDurationMinutes(wObj.duration ?? '--')}',
                  style: TextStyle(
                    color: context.appColors.gray,
                    fontSize: timeFontSize,
                    fontFamily: AppConstants.fontFamilyBody,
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
