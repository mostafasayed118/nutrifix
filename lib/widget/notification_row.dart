import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';

/// Typed data for one notification row.
class NotificationRowData {
  const NotificationRowData({
    this.image = '',
    this.title = '',
    this.body = '',
    this.time = '',
  });

  final String image;
  final String title;
  final String body;
  final String time;

  factory NotificationRowData.fromMap(Map<String, dynamic> map) {
    return NotificationRowData(
      image: map['image']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      body: map['body']?.toString() ?? '',
      time: map['time']?.toString() ?? '',
    );
  }
}

class NotificationRow extends StatelessWidget {
  final NotificationRowData nObj;
  const NotificationRow({super.key, required this.nObj});

  @override
  Widget build(BuildContext context) {
    final bool isSmallScreen = Responsive.of(context).isCompact;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: nObj.image.isEmpty
                ? SizedBox(
                    width: isSmallScreen ? 30 : 40,
                    height: isSmallScreen ? 30 : 40,
                  )
                : Image.asset(
                    nObj.image,
                    width: isSmallScreen ? 30 : 40,
                    height: isSmallScreen ? 30 : 40,
                    fit: BoxFit.cover,
                  ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nObj.title,
                  style: TextStyle(
                    color: context.appColors.black,
                    fontWeight: FontWeight.w500,
                    fontSize: isSmallScreen ? 12 : 14,
                    fontFamily: AppConstants.fontFamilyBody,
                  ),
                ),
                if (nObj.body.trim().isNotEmpty)
                  Text(
                    nObj.body,
                    style: TextStyle(
                      color: context.appColors.gray,
                      fontSize: isSmallScreen ? 11 : 13,
                      fontFamily: AppConstants.fontFamilyBody,
                    ),
                  ),
                Text(
                  nObj.time,
                  style: TextStyle(
                    color: context.appColors.gray,
                    fontSize: isSmallScreen ? 10 : 12,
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
