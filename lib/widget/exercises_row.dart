import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';

/// Typed data for one exercises row.
class ExercisesRowData {
  const ExercisesRowData({
    this.image = '',
    this.title = '',
    this.value = '',
  });

  final String image;
  final String title;
  final String value;

  factory ExercisesRowData.fromMap(Map<String, dynamic> map) {
    return ExercisesRowData(
      image: map['image']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      value: map['value']?.toString() ?? '',
    );
  }
}

class ExercisesRow extends StatelessWidget {
  final ExercisesRowData eObj;
  final VoidCallback onPressed;
  const ExercisesRow({super.key, required this.eObj, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: eObj.image.isEmpty
                ? const SizedBox(width: 60, height: 60)
                : Image.asset(
                    eObj.image,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                  ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eObj.title,
                  style: TextStyle(
                    color: context.appColors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  eObj.value,
                  style: TextStyle(color: context.appColors.gray, fontSize: 12),
                ),
              ],
            ),
          ),
          if (screenWidth >= 600)
            IconButton(
              onPressed: onPressed,
              icon: Image.asset(
                AppAssets.rightArrowNormalIcon,
                width: 24,
                height: 24,
                fit: BoxFit.contain,
              ),
            ),
        ],
      ),
    );
  }
}
