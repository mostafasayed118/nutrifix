import 'package:flutter/material.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';

/// Shared labeled text field used by the meal and workout plan forms.
///
/// The pipeline-specific leading icon is passed as [prefix]. [requireValidator]
/// keeps the workout form's contract that a validator is always supplied; the
/// meal form leaves fields unvalidated at the widget level.
class CustomInputField extends StatelessWidget {
  const CustomInputField({
    super.key,
    required this.label,
    required this.controller,
    required this.prefix,
    this.validator,
    this.keyboardType,
    bool requireValidator = false,
  }) : assert(
          !requireValidator || validator != null,
          'validator is required when requireValidator is true',
        );

  final String label;
  final TextEditingController controller;
  final Widget prefix;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;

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
            child: prefix,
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
