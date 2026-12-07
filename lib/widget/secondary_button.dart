import 'package:flutter/material.dart';
import 'package:nutrifix/core/utils/app_colors.dart';

class SecondaryButton extends StatelessWidget {
  final VoidCallback onPress;
  final IconData icon;
  const SecondaryButton({super.key, required this.onPress, required this.icon});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPress,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColor.primarySurface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColor.onPrimary, size: 23),
      ),
    );
  }
}
