import 'package:flutter/material.dart';

import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';

class CustomInputFieldWorkout extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final String iconPath;
  final TextInputType? keyboardType;

  const CustomInputFieldWorkout({
    super.key,
    required this.label,
    required this.controller,
    required this.validator,
    required this.iconPath,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        cursorColor: AppColor.primaryColor4,
        keyboardType: keyboardType,
        controller: controller,
        decoration: InputDecoration(
          enabledBorder: OutlineInputBorder(
            borderRadius: const BorderRadius.all(Radius.circular(35)),
            borderSide: BorderSide(width: 1.0, color: AppColor.primaryBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: const BorderRadius.all(Radius.circular(35)),
            borderSide: BorderSide(width: 1.0, color: AppColor.primaryColor4),
          ),
          prefixIcon: Container(
            alignment: Alignment.center,
            width: screenWidth * 0.05,
            height: screenWidth * 0.05,
            child: Image.asset(
              iconPath,
              width: screenWidth * 0.06,
              height: screenWidth * 0.06,
              fit: BoxFit.contain,
            ),
          ),
          labelText: label,
          labelStyle: TextStyle(
            color: AppColor.primaryText,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: AppStrings.fontFamilyPoppins,
          ),
          border: OutlineInputBorder(
            borderRadius: const BorderRadius.all(Radius.circular(35)),
            borderSide: BorderSide(width: 1.0, color: AppColor.primaryBorder),
          ),
        ),
        validator: validator,
      ),
    );
  }
}
