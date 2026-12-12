import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';

class PrimaryButton extends StatelessWidget {
  final IconData icon;
  final String btnName;
  final VoidCallback onPress;
  final bool selected;
  const PrimaryButton({
    super.key,
    required this.icon,
    required this.btnName,
    required this.onPress,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    // 50px is the design height; enlarged text needs the extra room or the row
    // clips the label.
    final double textScale = MediaQuery.textScalerOf(context).scale(1.0);
    return Expanded(
      child: InkWell(
        onTap: onPress,
        child: Container(
          height: 50 + (textScale - 1).clamp(0.0, 1.0) * 34,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: context.appColors.primaryColor1,
                blurRadius: 2,
                offset: const Offset(0, 0.5),
                spreadRadius: 0.5,
              ),
            ],
            color: selected
                ? context.appColors.primarySurface
                : context.appColors.white,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  color: selected
                      ? context.appColors.onPrimary
                      : context.appColors.black),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  btnName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    color: selected
                        ? context.appColors.onPrimary
                        : context.appColors.black,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
