import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/widget/normal_button.dart';
import 'package:flutter/material.dart';

import '../core/utils/app_colors.dart';

class FindEatCell extends StatelessWidget {
  final Map fObj;
  final int index;
  final VoidCallback onSelect;
  const FindEatCell({
    super.key,
    required this.index,
    required this.fObj,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    bool isEvent = index % 2 == 0;
    return Container(
      margin: const EdgeInsets.all(8),
      width: media.width * 0.5,
      decoration: BoxDecoration(
        color: isEvent
            ? AppColor.primaryColor4.withValues(alpha: 0.3)
            : AppColor.primaryColor7.withValues(alpha: 0.3),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(75),
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Image.asset(
              fObj["image"].toString(),
              width: media.width * 0.3,
              height: media.width * 0.25,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Text(
              fObj["name"],
              style: TextStyle(
                color: AppColor.black,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Text(
              fObj["number"],
              style: TextStyle(color: AppColor.gray, fontSize: 12),
            ),
          ),
          const SizedBox(height: 15),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: SizedBox(
              width: 100,
              height: 35,
              child: NormalButton(
                textColor: AppColor.onPrimary,
                text: AppStrings.select,
                onPressed: onSelect,
                backgroundColor:
                    isEvent ? AppColor.primaryColor4 : AppColor.primarySurface,
                widthSize: 98,
                heightSize: 30,
                borderColor:
                    isEvent ? AppColor.primaryColor4 : AppColor.primarySurface,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
