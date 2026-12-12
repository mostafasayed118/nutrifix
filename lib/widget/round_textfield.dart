// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';

class RoundTextfield extends StatelessWidget {
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final int? maxLength;
  final String hintText;
  final String iconPath;
  final EdgeInsets? margin;
  final Widget? rightIcon;
  final bool obscureText;
  final Function(String)? onChanged;

  final void Function()? onTap;

  const RoundTextfield({
    super.key,
    this.controller,
    this.validator,
    this.keyboardType,
    required this.hintText,
    required this.iconPath,
    this.margin,
    this.rightIcon,
    this.obscureText = false,
    this.onChanged,
    this.onTap,
    this.maxLength,
  });

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      margin: margin,
      decoration: BoxDecoration(
        color: context.appColors.gray.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(
          (screenWidth * 0.04).clamp(8.0, 12.0),
        ),
      ),
      child: TextFormField(
        maxLength: maxLength,
        onTap: onTap,
        onChanged: onChanged,
        cursorColor: context.appColors.primaryColor4,
        obscureText: obscureText,
        keyboardType: keyboardType,
        controller: controller,
        validator: validator,
        decoration: InputDecoration(
          counterStyle: TextStyle(
            fontFamily: AppConstants.fontFamilyBody,
            fontWeight: FontWeight.w700,
            color: context.appColors.primaryColor4,
            fontSize: Responsive.of(context).resolveFontSize(14),
          ),
          contentPadding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.05,
            vertical: screenHeight * 0.02,
          ),
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          hintText: hintText,
          hintStyle: TextStyle(
            fontFamily: AppConstants.fontFamilyBody,
            fontWeight: FontWeight.w700,
            color: context.appColors.primaryText,
          ),
          suffixIcon: rightIcon,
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
          helperStyle: TextStyle(
            color: context.appColors.gray,
            fontSize: Responsive.of(context).resolveFontSize(11),
            fontWeight: FontWeight.w500,
            fontFamily: AppConstants.fontFamilyBody,
          ),
        ),
      ),
    );
  }
}
