import 'package:flutter/material.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';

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
              AppStrings.activityProgress,
              style: TextStyle(
                color: AppColor.black,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: AppStrings.fontFamilyPoppins,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${AppStrings.todayTarget}: $target',
              style: TextStyle(
                color: AppColor.gray,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                fontFamily: AppStrings.fontFamilyBody,
              ),
            ),
          ],
        ),
        Container(
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: AppColor.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColor.primaryBorder),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton(
              value: monthly ? AppStrings.monthly : AppStrings.weekly,
              items: [AppStrings.weekly, AppStrings.monthly]
                  .map(
                    (name) => DropdownMenuItem(
                      value: name,
                      child: Text(
                        name,
                        style: TextStyle(
                          color: AppColor.gray,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          fontFamily: AppStrings.fontFamilyBody,
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                onRangeChanged(value == AppStrings.monthly);
              },
              icon: Icon(
                Icons.expand_more,
                color: AppColor.primaryText,
              ),
              hint: Text(
                AppStrings.weekly,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColor.primaryText,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppStrings.fontFamilyBody,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
