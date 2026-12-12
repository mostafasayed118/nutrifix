import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:simple_animation_progress_bar/simple_animation_progress_bar.dart';

/// Typed data for the today-nutrition summary row.
class NutritionRowData {
  const NutritionRowData({
    this.title = '',
    this.image = '',
    this.value = 0,
    this.unitName = '',
    this.maxValue = 0,
  });

  final String title;
  final String image;
  final double value;
  final String unitName;
  final double maxValue;

  factory NutritionRowData.fromMap(Map<String, dynamic> map) {
    double parseNum(Object? raw) => raw is num
        ? raw.toDouble()
        : double.tryParse(raw?.toString() ?? '') ?? 0;
    return NutritionRowData(
      title: map['title']?.toString() ?? '',
      image: map['image']?.toString() ?? '',
      value: parseNum(map['value']),
      unitName: map['unit_name']?.toString() ?? '',
      maxValue: parseNum(map['max_value']),
    );
  }
}

class NutritionRow extends StatelessWidget {
  final NutritionRowData nObj;
  const NutritionRow({super.key, required this.nObj});

  String _formatValue(double value) {
    if (value == value.truncateToDouble()) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    var val = nObj.value;
    var maxVal = nObj.maxValue;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 15),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                nObj.title,
                style: TextStyle(
                  color: context.appColors.black,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 4),
              if (nObj.image.isNotEmpty)
                Image.asset(nObj.image, width: 15, height: 15)
              else
                const SizedBox(width: 15, height: 15),
              const Spacer(),
              Text(
                "${_formatValue(nObj.value)} ${nObj.unitName}",
                style: TextStyle(
                  color: context.appColors.gray,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LayoutBuilder(
            builder: (context, constraints) {
              return SimpleAnimationProgressBar(
                height: 10,
                width: constraints.maxWidth,
                backgroundColor: context.appColors.lightGray,
                foregroundColor: context.appColors.primaryColor1,
                ratio: maxVal > 0 ? val / maxVal : 0,
                direction: Axis.horizontal,
                curve: Curves.fastLinearToSlowEaseIn,
                duration: const Duration(seconds: 5),
                borderRadius: BorderRadius.circular(7.5),
                gradientColor: LinearGradient(
                  colors: context.appColors.primaryG4,
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
