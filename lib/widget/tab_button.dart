import 'package:fitness_workout_app_1/core/utils/responsive.dart';
import 'package:flutter/material.dart';

import '../core/utils/app_colors.dart';

class TabButton extends StatelessWidget {
  final String icon;
  final String selectIcon;
  final String label;
  final VoidCallback onTap;
  final bool isSelected;

  const TabButton({
    super.key,
    required this.icon,
    required this.selectIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSmallScreen = Responsive.of(context).isCompact;

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  isSelected ? selectIcon : icon,
                  width: isSmallScreen ? 20 : 25,
                  height: isSmallScreen ? 24 : 29,
                  fit: BoxFit.fitWidth,
                ),
                SizedBox(height: isSelected ? 6 : 10),
                if (isSelected)
                  Container(
                    width: 3,
                    height: 3,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: AppColor.primaryG1,
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
