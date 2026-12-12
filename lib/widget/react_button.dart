import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';

class MyReactButton extends StatelessWidget {
  final VoidCallback onPress;
  final IconData icon;
  final String btnName;
  const MyReactButton({
    super.key,
    required this.onPress,
    required this.btnName,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPress,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320, minHeight: 56),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: context.appColors.white,
          boxShadow: [
            BoxShadow(
              color: context.appColors.primaryColor1,
              blurRadius: 3,
              offset: const Offset(0, 0.5),
              spreadRadius: 0.5,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: context.appColors.primaryText),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                btnName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: context.appColors.primaryText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
