import 'package:animated_toggle_switch/animated_toggle_switch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_detail_data.dart';

class UpcomingWorkoutRow extends StatefulWidget {
  final UpcomingWorkoutData wObj;
  const UpcomingWorkoutRow({super.key, required this.wObj});

  @override
  State<UpcomingWorkoutRow> createState() => _UpcomingWorkoutRowState();
}

class _UpcomingWorkoutRowState extends State<UpcomingWorkoutRow> {
  bool positive = false;

  @override
  Widget build(BuildContext context) {
    final bool isSmallScreen = Responsive.of(context).isCompact;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.appColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: context.appColors.shadow, blurRadius: 2)],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: widget.wObj.image.isEmpty
                ? SizedBox(
                    width: isSmallScreen ? 40 : 50,
                    height: isSmallScreen ? 40 : 50,
                  )
                : Image.asset(
                    widget.wObj.image,
                    width: isSmallScreen ? 40 : 50,
                    height: isSmallScreen ? 40 : 50,
                    fit: BoxFit.cover,
                  ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.wObj.title,
                  style: TextStyle(
                    color: context.appColors.black,
                    fontSize: isSmallScreen ? 12 : 15,
                    fontWeight: FontWeight.w600,
                    fontFamily: AppConstants.fontFamilyPoppins,
                  ),
                ),
                Text(
                  widget.wObj.time,
                  style: TextStyle(
                    color: context.appColors.gray.withValues(alpha: 0.7),
                    fontSize: isSmallScreen ? 9 : 11,
                    fontWeight: FontWeight.w500,
                    fontFamily: AppConstants.fontFamilyBody,
                  ),
                ),
              ],
            ),
          ),
          CustomAnimatedToggleSwitch<bool>(
            current: positive,
            values: const [false, true],
            dif: 0.0,
            indicatorSize: const Size.square(30.0),
            animationDuration: const Duration(milliseconds: 200),
            animationCurve: Curves.linear,
            onChanged: (b) => setState(() => positive = b),
            iconBuilder: (context, local, global) {
              return const SizedBox();
            },
            defaultCursor: SystemMouseCursors.click,
            onTap: () => setState(() => positive = !positive),
            iconsTappable: false,
            wrapperBuilder: (context, global, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    left: 10.0,
                    right: 10.0,
                    height: 30.0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: isSmallScreen
                            ? positive
                                ? context.appColors.primaryColor1
                                : context.appColors.gray.withValues(alpha: 0.3)
                            : positive
                                ? context.appColors.primaryColor1
                                : context.appColors.gray.withValues(alpha: 0.3),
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
                    borderRadius: const BorderRadius.all(Radius.circular(50.0)),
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
    );
  }
}
