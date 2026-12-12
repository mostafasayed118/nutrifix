import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';

class SecondaryButton extends StatelessWidget {
  final VoidCallback onPress;
  final IconData icon;
  const SecondaryButton({super.key, required this.onPress, required this.icon});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPress,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: context.appColors.primarySurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: context.appColors.onPrimary, size: 23),
          ),
        ),
      ),
    );
  }
}
