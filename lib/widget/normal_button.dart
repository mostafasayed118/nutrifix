import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';

class NormalButton extends StatelessWidget {
  final Color textColor;
  final Color borderColor;
  final String text;
  final VoidCallback onPressed;
  final Color backgroundColor;
  final double widthSize;
  final double heightSize;
  final double fontSize;
  final FontWeight? fontWeight;
  final TextAlign? textAlign;
  final String? fontFamily;

  const NormalButton({
    super.key,
    required this.textColor,
    required this.text,
    required this.onPressed,
    required this.backgroundColor,
    required this.widthSize,
    required this.heightSize,
    required this.borderColor,
    required this.fontSize,
    this.fontWeight,
    this.textAlign,
    this.fontFamily,
  });

  @override
  Widget build(BuildContext context) {
    // Cap the fixed design width at what the parent offers. A plain
    // ConstrainedBox (not a LayoutBuilder) keeps intrinsic queries from
    // AlertDialog and similar parents working.
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: widthSize),
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 2),
          boxShadow: [
            BoxShadow(
              blurRadius: 0.5,
              color: context.appColors.shadow,
              offset: const Offset(0, 0.5),
            ),
          ],
        ),
        child: MaterialButton(
          onPressed: onPressed,
          minWidth: widthSize,
          height: heightSize,
          padding: EdgeInsets.zero,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: widthSize,
              minHeight: heightSize,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              // Scale the label down instead of clipping it when the system
              // text scale outgrows the designed button height.
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    text,
                    maxLines: 1,
                    style: TextStyle(
                      color: textColor,
                      fontSize: fontSize,
                      fontWeight: fontWeight ?? FontWeight.w700,
                      fontFamily: AppConstants.fontFamilyBody,
                    ),
                    textAlign: textAlign,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
