import 'package:flutter/material.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';

class TitleSubtitleCell extends StatelessWidget {
  final String title;
  final String subtitle;
  const TitleSubtitleCell({
    super.key,
    required this.title,
    required this.subtitle,
  });

  static final borderRadius = BorderRadius.circular(12);
  static final boxShadow = [BoxShadow(color: AppColor.shadow, blurRadius: 2)];

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: borderRadius,
        boxShadow: boxShadow,
      ),
      child: Column(
        children: [
          Text(
            title,
            style: textTheme.titleLarge?.copyWith(
              color: AppColor.primaryColor4,
              fontWeight: FontWeight.w600,
              fontSize: 14,
              fontFamily: AppStrings.fontFamilyBody,
            ),
          ),
          SizedBox(height: mediaQuery.size.height * 0.01),
          Text(
            subtitle,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColor.gray,
              fontSize: 12,
              fontFamily: AppStrings.fontFamilyBody,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
