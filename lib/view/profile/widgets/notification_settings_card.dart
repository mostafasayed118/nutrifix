import 'package:animated_toggle_switch/animated_toggle_switch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

class NotificationSettingsCard extends StatelessWidget {
  const NotificationSettingsCard({
    super.key,
    required this.enabled,
    required this.onChanged,
  });

  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 10,
        horizontal: 15,
      ),
      decoration: BoxDecoration(
        color: context.appColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: context.appColors.shadow, blurRadius: 2),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.notifications,
            style: TextStyle(
              color: context.appColors.black,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 48,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  "assets/images/Icon_Notif.png",
                  height: 15,
                  width: 15,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Text(
                    l10n.popUpNotification,
                    style: TextStyle(
                      color: context.appColors.black,
                      fontSize: 12,
                      fontFamily: AppConstants.fontFamilyBody,
                    ),
                  ),
                ),
                CustomAnimatedToggleSwitch<bool>(
                  current: enabled,
                  values: const [false, true],
                  dif: 0.0,
                  indicatorSize: const Size.square(30.0),
                  animationDuration: const Duration(
                    milliseconds: 200,
                  ),
                  animationCurve: Curves.linear,
                  onChanged: onChanged,
                  iconBuilder: (context, local, global) {
                    return const SizedBox();
                  },
                  defaultCursor: SystemMouseCursors.click,
                  onTap: () => onChanged(!enabled),
                  iconsTappable: false,
                  wrapperBuilder: (context, global, child) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          left: 2.0,
                          right: 2.0,
                          height: 30.0,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: enabled
                                  ? context.appColors.primaryColor1
                                  : context.appColors.gray
                                      .withValues(alpha: 0.3),
                              borderRadius: const BorderRadius.all(
                                Radius.circular(50.0),
                              ),
                            ),
                          ),
                        ),
                        child,
                      ],
                    );
                  },
                  foregroundIndicatorBuilder: (context, global) {
                    return SizedBox.fromSize(
                      size: const Size(10, 10),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: context.appColors.white,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(50.0),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: context.appColors.shadow,
                              spreadRadius: 0.05,
                              blurRadius: 1.1,
                              offset: const Offset(0.0, 0.8),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
